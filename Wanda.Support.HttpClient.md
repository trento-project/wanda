# `Wanda.Support.HttpClient`
[🔗](https://github.com/trento-project/wanda/blob/main/lib/wanda/support/http_client.ex#L4)

HTTP client behaviour wrapping `HTTPoison`. The default implementation forwards
to HTTPoison; callers resolve the implementation from the `:http_client`
application env, and tests substitute a Mox mock.

# `post`

```elixir
@callback post(url :: String.t(), body :: binary(), headers :: list()) ::
  {:ok, HTTPoison.Response.t()} | {:error, HTTPoison.Error.t()}
```

---

*Consult [api-reference.md](api-reference.md) for complete listing*
