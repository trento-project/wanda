# SPDX-FileCopyrightText: SUSE LLC
# SPDX-License-Identifier: GPL-3.0-or-later

defmodule Wanda.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children =
      [
        # Start the Ecto repository
        Wanda.Repo,
        # Start the Telemetry supervisor
        WandaWeb.Telemetry,
        {DynamicSupervisor, strategy: :one_for_one, name: Wanda.Executions.Supervisor},
        {DynamicSupervisor, strategy: :one_for_one, name: Wanda.Operations.Supervisor}
      ] ++
        endpoint_children() ++
        Application.get_env(:wanda, :children, [])

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: Wanda.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    if endpoint_enabled?(), do: WandaWeb.Endpoint.config_change(changed, removed)
    :ok
  end

  # The endpoint can be disabled when wanda is embedded in another Phoenix
  # application that mounts `WandaWeb.Router` in its own endpoint.
  defp endpoint_children do
    if endpoint_enabled?(), do: [WandaWeb.Endpoint], else: []
  end

  defp endpoint_enabled?, do: Application.get_env(:wanda, :endpoint_enabled, true)
end
