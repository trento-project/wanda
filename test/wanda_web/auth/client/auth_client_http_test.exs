# SPDX-FileCopyrightText: SUSE LLC
# SPDX-License-Identifier: GPL-3.0-or-later

defmodule WandaWeb.Auth.Client.HTTPClientTest do
  use ExUnit.Case, async: true

  import Mox

  alias Wanda.Support.HttpClient.Mock, as: HttpClientMock
  alias WandaWeb.Auth.Client.HttpClient, as: AuthHttpClient

  @introspection_url "http://localhost:4000/api/session/token/introspect"

  setup :verify_on_exit!

  describe "token introspection" do
    test "returns error on non successful responses" do
      for status_code <- [400, 401, 403, 404, 500] do
        expect(HttpClientMock, :post, fn _, _, _ -> ok_response(status_code, "") end)

        assert {:error, :unable_to_get_introspect_response} =
                 AuthHttpClient.introspect_token("token")
      end
    end

    test "returns error on request failure" do
      expect(HttpClientMock, :post, fn _, _, _ ->
        {:error, %HTTPoison.Error{reason: :econnrefused}}
      end)

      assert {:error, :unable_to_get_introspect_response} =
               AuthHttpClient.introspect_token("token")
    end

    test "returns error the decoding failure" do
      expect(HttpClientMock, :post, fn _, _, _ -> ok_response(200, "invalid_json") end)

      assert {:error, :cannot_decode_introspect_response} =
               AuthHttpClient.introspect_token("token")
    end

    test "returns the token introspection result" do
      expect(HttpClientMock, :post, fn @introspection_url, body, headers ->
        assert %{"token" => "token"} == Jason.decode!(body)
        assert [{"Content-type", "application/json"}] == headers

        ok_response(
          200,
          "{\"active\": true, \"sub\": 1, \"abilities\": [{\"name\": \"foo\", \"resource\": \"bar\"}]}"
        )
      end)

      assert {:ok, %{active: true, sub: 1, abilities: [%{name: "foo", resource: "bar"}]}} ==
               AuthHttpClient.introspect_token("token")
    end
  end

  defp ok_response(status_code, body),
    do: {:ok, %HTTPoison.Response{status_code: status_code, body: body}}
end
