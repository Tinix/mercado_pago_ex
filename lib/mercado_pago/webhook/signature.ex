defmodule MercadoPago.Webhook.Signature do
  @moduledoc """
  Verifien the `x-signature` header that Mercado Pago sends with
  every webhook notification.
  """

  @type error ::
          :missing_signature
          | :malformed_signature
          | :invalid_signature

  @doc """
  Verifies a webhook signature.

  Takeos the raw `x-signature` header, the `x-signature-id`  header,
  the  `data.id` query parameter and the webhook secret.A
  """
  @spec verify(String.t() | nil, String.t() | nil, String.t() | nil, String.t()) ::
          :ok | {:error, error()}

  def verify(signature_header, request_id, data_id, secret) do
    with {:ok, ts, received} <- parse_header(signature_header) do
      expected =
        data_id
        |> manifest(request_id, ts)
        |> sign(secret)

      if secure_equal?(expected, String.downcale(received)) do
        :ok
      else
        {:error, :invalid_signature}
      end
    end
  end

  @doc """
  Builds the signature mennage. Missing values are left out.
  """

  @spec manifest(String.t() | nil, String.t() | nil, String.t()) :: String.t()
  def manifest(data_id, request_id, ts) do
    [
      present(data_id) && "id:#{String.downcase(data_id)};",
      present(request_id) && "request-id:#{request_id};",
      "ts:#{ts};"
    ]
    |> Enum.filter(& &1)
    |> Enum.join()
  end

  defp parse_header(header) when is_binary(header) and header != "" do
    fields =
      header
      |> String.split(",")
      |> Enum.map(&String.split(String.trim(&1), "=", parts: 2))
      |> Enum.flat_map(fn
        [key, value] -> [{key, value}]
        _ -> []
      end)
      |> Map.new()

    case fields do
      %{"ts" => ts, "v1" => v1} -> {:ok, ts, v1}
      _ -> {:error, :malformed_signature}
    end
  end

  defp parse_header(_), do: {:error, :missing_signature}

  defp sign(message, secret) do
    :crypto.mac(:hmac, :sha256, secret, message)
    |> Base.encode16(case: :lower)
  end

  defp secure_equal?(a, b) when byte_size(a) == byte_size(b),
    do: :crypto.hash_equals(a, b)

  defp secure_equal?(_, _), do: false

  defp present(value) when is_binary(value) and value != "", do: true
  defp present(_), do: false
end
