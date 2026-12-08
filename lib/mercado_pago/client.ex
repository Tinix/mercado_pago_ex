defmodule MercadoPago.Client do
  @moduledoc """

  HTTP client for Mercado Pago API.

  A client holds the credentials of single a Mercado Pago account,
  so each tenant can use its own access token.

  """

  @base_url "https://api.mercadopago.com"

  @derive {Inspect, except: [:req]}
  @enforce_keys [:req]
  defstruct [:req]

  @type t :: %__MODULE__{req: Req.Request.t()}
  @type result :: {:ok, term()} | {:error, term()}

  @spec new(keyword()) :: t()
  def new(opts) do
    access_token = Keyword.fetch!(opts, :access_token)

    req =
      Req.new(
        base_url: Keyword.get(opts, :base_url, @base_url),
        auth: {:bearer, access_token},
        receive_timeout: Keyword.get(opts, :receive_timeout, 15_000)
      )
      |> Req.merge(Keyword.get(opts, :req_options, []))

    %__MODULE__{req: req}
  end

  @spec get(t(), String.t(), keyword()) :: result()
  def get(%__MODULE__{req: req}, path, opts \\ []) do
    req
    |> Req.get(Keyword.put(opts, :url, path))
    |> handle_response()
  end

  @spec post(t(), String.t(), map(), keyword()) :: result()
  def post(%__MODULE__{req: req}, path, body, opts \\ []) do
    req
    |> Req.post(Keyword.merge(opts, url: path, json: body))
    |> handle_response()
  end

  defp handle_response({:ok, %Req.Response{status: status, body: body}})
       when status in 200..299,
       do: {:ok, body}

  defp handle_response({:ok, %Req.Response{status: status, body: body}}),
    do: {:error, {:http_error, status, body}}

  defp handle_response({:error, exception}), do: {:error, exception}
end
