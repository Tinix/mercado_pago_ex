defmodule MercadoPago.Webhood.SignatureTest do
  use ExUnit.Case, async: true

  alias MercadoPago.Webhook.Signature

  @secret "test-secret"
  @request_id "2066ca19-c6f1-498a-be75-1923005edd06"
  @data_id "ORD01JQ4S4KY8HWQ6NA5PXB65B3D3"
  @ts "1742505638683"
  @valid_v1 "d568551a3929afe312cfd5771e3fe9365a9ee7fbccd97712645be11c30059a51"

  describe "manifest/3" do
    test "lowercases data.id and joins all fields" do
      assert Signature.manifest(@data_id, @request_id, @ts) ==
               "id:ord01jq4s4ky8hwq6na5pxb65b3d3;request-id:#{@request_id};ts:#{@ts};"
    end

    test "leaves out missing values" do
      assert Signature.manifest(nil, "", @ts) == "ts:#{@ts};"
    end
  end

  describe "verify/4" do
    test "accepts a valid signature" do
      header = "ts=#{@ts},v1=#{@valid_v1}"
      assert :ok = Signature.verify(header, @request_id, @data_id, @secret)
    end

    test "accepts a valid signature when only ts is present" do
      v1 = "cebad2f795d04b5f6bb7ec6ab4b98d686f7c1c97340a3aafa08c33e01850de88"
      assert :ok = Signature.verify("ts=#{@ts},v1=#{v1}", nil, nil, @secret)
    end

    test "rejects a signature made with another secret" do
      header = "ts=#{@ts},v1=#{@valid_v1}"

      assert {:error, :invalid_signature} =
               Signature.verify(header, @request_id, @data_id, "wrong-secret")
    end

    test "rejects a tampered data.id" do
      header = "ts=#{@ts},v1=#{@valid_v1}"

      assert {:error, :invalid_signature} =
               Signature.verify(header, @request_id, "ORD-OTHER", @secret)
    end

    test "rejects a missing header" do
      assert {:error, :missing_signature} =
               Signature.verify(nil, @request_id, @data_id, @secret)
    end

    test "rejects a malformed header" do
      assert {:error, :malformed_signature} =
               Signature.verify("garbage", @request_id, @data_id, @secret)
    end
  end
end
