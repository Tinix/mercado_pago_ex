# MercadoPago Ex

Elixir client for the [Mercado Pago](https://www.mercadopago.com.ar/developers) API, built to be reused across Phoenix applications.

> **Status:** early development. The API is not stable yet and the package is not published on Hex.

## Goals

- Create payments and checkout preferences
- Manage subscriptions (preapprovals)
- Receive and validate webhook notifications
- Support multiple Mercado Pago accounts (one access token per account)
- Testable without hitting the real API, using `Req.Test`

## Requirements

- Elixir 1.16 or later
- A Mercado Pago access token ([credentials](https://www.mercadopago.com.ar/developers/en/docs/your-integrations/credentials))

## Installation

Until it is published on Hex, add it from GitHub in your `mix.exs`:

```elixir
def deps do
  [
    {:mercado_pago_ex, github: "Tinix/mercado_pago_ex", branch: "develop"}
  ]
end
```

Then run:

```bash
mix deps.get
```

## Configuration

Never commit your credentials. Keep the access token in an environment variable:

```bash
export MERCADO_PAGO_ACCESS_TOKEN="your-access-token"
```

## Contributing

Contributions are welcome. Work happens on the `develop` branch:

1. Fork the repository
2. Create a branch from `develop`
3. Run `mix format` and `mix test` before opening a pull request
4. Open a pull request against `develop`

Please read the [Code of Conduct](CODE_OF_CONDUCT.md) before participating.

## Contact

Daniel Tinivella — [dtinivella@gmail.com](mailto:dtinivella@gmail.com) — [@Tinix](https://github.com/Tinix)

## License

Released under the [MIT License](LICENSE).
