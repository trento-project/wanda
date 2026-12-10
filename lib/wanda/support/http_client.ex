# SPDX-FileCopyrightText: SUSE LLC
# SPDX-License-Identifier: GPL-3.0-or-later

defmodule Wanda.Support.HttpClient do
  @moduledoc """
  HTTP client behaviour wrapping `HTTPoison`. The default implementation forwards
  to HTTPoison; callers resolve the implementation from the `:http_client`
  application env, and tests substitute a Mox mock.
  """

  @behaviour __MODULE__

  @callback post(url :: String.t(), body :: binary(), headers :: list()) ::
              {:ok, HTTPoison.Response.t()} | {:error, HTTPoison.Error.t()}

  @impl true
  def post(url, body, headers), do: HTTPoison.post(url, body, headers)
end
