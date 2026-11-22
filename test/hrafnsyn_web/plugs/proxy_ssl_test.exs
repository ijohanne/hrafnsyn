defmodule HrafnsynWeb.Plugs.ProxySSLTest do
  use ExUnit.Case, async: false

  import Plug.Conn
  import Plug.Test

  alias HrafnsynWeb.Endpoint
  alias HrafnsynWeb.Plugs.ProxySSL

  setup do
    original_config = Application.fetch_env!(:hrafnsyn, Endpoint)

    on_exit(fn ->
      Application.put_env(:hrafnsyn, Endpoint, original_config)
    end)

    :ok
  end

  test "production runtime defaults redirect HTTP at the endpoint" do
    host = "tracks.example.com"
    variables = ["HRAFNSYN_FORCE_SSL", "PHX_HOST", "SECRET_KEY_BASE"]
    original = Enum.map(variables, &{&1, System.get_env(&1)})

    runtime_config =
      try do
        System.delete_env("HRAFNSYN_FORCE_SSL")
        System.put_env("PHX_HOST", host)
        System.put_env("SECRET_KEY_BASE", String.duplicate("test", 16))
        Config.Reader.read!("config/runtime.exs", env: :prod)
      after
        Enum.each(original, fn
          {name, nil} -> System.delete_env(name)
          {name, value} -> System.put_env(name, value)
        end)
      end

    configure_endpoint(runtime_config[:hrafnsyn][Endpoint])

    conn = Endpoint.call(conn(:get, "http://#{host}/users/log-in"), [])

    assert conn.halted
    assert conn.status == 301
    assert get_resp_header(conn, "location") == ["https://#{host}/users/log-in"]
  end

  test "rewrites forwarded scheme, host, and port for trusted proxies and marks cookies secure" do
    configure_endpoint(
      proxy_headers: [
        trusted_proxies: ["127.0.0.0/8"],
        rewrite_on: [:x_forwarded_proto, :x_forwarded_host, :x_forwarded_port]
      ],
      ssl_redirect: [enabled: false]
    )

    conn =
      :get
      |> conn("/")
      |> Map.put(:remote_ip, {127, 0, 0, 1})
      |> put_req_header("x-forwarded-proto", "https")
      |> put_req_header("x-forwarded-host", "tracks.example.com")
      |> put_req_header("x-forwarded-port", "443")
      |> ProxySSL.call([])
      |> put_resp_cookie("session", "token")

    assert conn.scheme == :https
    assert conn.host == "tracks.example.com"
    assert conn.port == 443
    assert conn.resp_cookies["session"].secure
  end

  test "ignores forwarded headers from untrusted peers" do
    configure_endpoint(
      proxy_headers: [
        trusted_proxies: ["127.0.0.0/8"],
        rewrite_on: [:x_forwarded_proto, :x_forwarded_host, :x_forwarded_port]
      ],
      ssl_redirect: [enabled: false]
    )

    conn =
      :get
      |> conn("/")
      |> Map.put(:remote_ip, {203, 0, 113, 10})
      |> put_req_header("x-forwarded-proto", "https")
      |> put_req_header("x-forwarded-host", "tracks.example.com")
      |> put_req_header("x-forwarded-port", "443")
      |> ProxySSL.call([])

    assert conn.scheme == :http
    assert conn.host == "www.example.com"
    assert conn.port == 80
  end

  test "adds hsts without redirecting trusted proxied https requests when ssl redirects are enabled" do
    configure_endpoint(
      proxy_headers: [
        trusted_proxies: ["127.0.0.0/8"],
        rewrite_on: [:x_forwarded_proto, :x_forwarded_host, :x_forwarded_port]
      ],
      ssl_redirect: [
        enabled: true,
        host: "tracks.example.com",
        exclude: [paths: ["/metrics"], hosts: ["localhost", "127.0.0.1"]]
      ]
    )

    conn =
      :get
      |> conn("/")
      |> Map.put(:remote_ip, {127, 0, 0, 1})
      |> put_req_header("x-forwarded-proto", "https")
      |> put_req_header("x-forwarded-host", "tracks.example.com")
      |> put_req_header("x-forwarded-port", "443")
      |> ProxySSL.call([])

    assert conn.scheme == :https
    assert conn.status == nil
    assert get_resp_header(conn, "strict-transport-security") != []
  end

  test "redirects direct http requests to https when ssl redirects are enabled" do
    configure_endpoint(
      proxy_headers: [
        trusted_proxies: ["127.0.0.0/8"],
        rewrite_on: [:x_forwarded_proto, :x_forwarded_host, :x_forwarded_port]
      ],
      ssl_redirect: [
        enabled: true,
        host: "tracks.example.com",
        exclude: [paths: ["/metrics"], hosts: ["localhost", "127.0.0.1"]]
      ]
    )

    conn =
      :get
      |> conn("/")
      |> Map.put(:host, "tracks.example.com")
      |> Map.put(:remote_ip, {198, 51, 100, 42})
      |> ProxySSL.call([])

    assert conn.status == 301
    assert get_resp_header(conn, "location") == ["https://tracks.example.com/"]
  end

  defp configure_endpoint(overrides) do
    :hrafnsyn
    |> Application.fetch_env!(Endpoint)
    |> Keyword.merge(overrides)
    |> then(&Application.put_env(:hrafnsyn, Endpoint, &1))
  end
end
