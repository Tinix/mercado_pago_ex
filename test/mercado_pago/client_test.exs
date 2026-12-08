defmodule MercadoPago.ClientTest do
  use ExUnit.Case
  alias MercadoPago.Client

  defp client do
    Client.new(
      access_token: "TEST-token",
      req_options: [plug: {Req.Test, MercadoPago.Client}]
    )
  end

  test "sends the access token as a bearer header" do
    Req.Test.stub(MercadoPago.Client, fn conn ->
      assert Plug.Conn.get_req_header(conn, "authorization") == ["Bearer TEST-token"]
      Req.Test.json(conn, %{"id" => 123})
    end)

    assert {:ok, %{"id" => 123}} = Client.get(client(), "/v1/payments/123")
  end

  test "returns an error tuple on non-2xx responses" do
    Req.Test.stub(MercadoPago.Client, fn conn ->
      conn
      |> Plug.Conn.put_status(404)
      |> Req.Test.json(%{"message" => "not found"})
    end)

    assert {:error, {:http_error, 404, %{"message" => "not found"}}} =
             Client.get(client(), "/v1/payments/999")
  end

  test "does not leak the token when inspected" do
    refute inspect(client()) =~ "TEST-token"
  end
end
