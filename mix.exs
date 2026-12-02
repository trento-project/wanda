# SPDX-FileCopyrightText: SUSE LLC
# SPDX-License-Identifier: GPL-3.0-or-later

defmodule Wanda.MixProject do
  use Mix.Project

  @source_url "https://github.com/trento-project/wanda"

  def project do
    [
      app: :wanda,
      version: get_version(),
      elixir: "~> 1.15",
      elixirc_paths: elixirc_paths(Mix.env()),
      start_permanent: Mix.env() == :prod,
      aliases: aliases(),
      deps: deps(),
      name: "Wanda",
      description:
        "Wanda is an open source platform for automated cluster checks, health monitoring, and remediation. It provides APIs for managing checks, executions, customizations, and integrations with the Trento Platform. Wanda helps ensure high availability and reliability for your infrastructure by automating best practices and compliance checks.",
      docs: docs(),
      test_coverage: [tool: ExCoveralls],
      dialyzer: [plt_add_apps: [:ex_unit]]
    ]
  end

  def cli do
    [
      preferred_envs: [
        coveralls: :test,
        "coveralls.github": :test,
        vcr: :test,
        "vcr.delete": :test,
        "vcr.check": :test,
        "vcr.show": :test
      ]
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger],
      mod: {Wanda.Application, []}
    ]
  end

  defp docs do
    [
      main: "api-reference",
      logo: "priv/static/images/trento.svg",
      extra_section: "Project Info",
      source_url: @source_url,
      extras: extras(),
      groups_for_modules: groups_for_modules(),
      nest_modules_by_prefix: [
        Wanda.Catalog,
        Wanda.Executions,
        Wanda.Messaging,
        WandaWeb
      ]
    ]
  end

  defp extras() do
    [
      "CHANGELOG.md"
    ]
  end

  defp groups_for_modules do
    [
      Executions: [
        ~r/Wanda.Executions*/
      ],
      Catalog: [
        ~r/Wanda.Catalog*/
      ],
      Messaging: [
        ~r/Wanda.Messaging*/
      ],
      Web: [
        ~r/WandaWeb*/
      ]
    ]
  end

  # Specifies which paths to compile per environment.
  defp elixirc_paths(:test),
    do: [
      "lib",
      "test/support",
      "demo"
    ]

  defp elixirc_paths(:demo),
    do: [
      "test/support/factory.ex",
      "demo",
      "lib"
    ]

  defp elixirc_paths(_), do: ["lib"]
  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:rhai_rustler, "~> 1.2.0"},
      {:rustler, ">= 0.0.0", optional: true},
      {:jason, "~> 1.4"},
      # see: https://github.com/pma/amqp/issues/231#issuecomment-2445049446
      {:ranch, "~> 2.4.0", override: true},
      {:gen_rmq, github: "trento-project/trnt_gen_rmq", ref: "v5.0.1"},
      {:yaml_elixir, "~> 2.9"},
      # TODO: PoC wanda embedding, use the merged contracts instead of the local ones.
      # Uncomment the git dependency, set the new ref and remove the path one.
      {:trento_contracts, path: "../contracts/elixir"},
      # {:trento_contracts,
      #  github: "trento-project/contracts",
      #  sparse: "elixir",
      #  ref: "6c64b180d0c1e4c97655a5043d714e5661c7fafc"},
      {:unplug, "~> 1.1.0"},
      # test deps
      {:ex_doc, "~> 0.29", only: [:dev, :test], runtime: false},
      {:credo, "~> 1.7", only: [:dev, :test], runtime: false},
      {:dialyxir, "~> 1.4.7", only: [:dev, :test], runtime: false},
      {:mox, "~> 1.0", only: :test},
      {:ex_machina, "~> 2.8.0", only: [:demo, :test]},
      {:faker, "~> 0.17", only: [:demo, :test]},
      {:excoveralls, "~> 0.10", only: :test},
      # phoenix deps
      {:phoenix, "~> 1.7.23"},
      {:phoenix_view, "~> 2.0"},
      {:phoenix_ecto, "~> 4.5"},
      {:ecto_sql, "~> 3.14"},
      {:postgrex, ">= 0.0.0"},
      {:telemetry_metrics, "~> 1.0"},
      {:telemetry_poller, "~> 1.0"},
      {:plug_cowboy, "~> 2.5"},
      {:open_api_spex, "~> 3.21"},
      {:ecto, "~> 3.14"},
      {:plug, "~> 1.19", override: true},
      {:bodyguard, "~> 2.4"},
      {:httpoison, "== 2.3.0"},
      {:exvcr, "~> 0.11", only: :test}
    ]
  end

  # Aliases are shortcuts or tasks specific to the current project.
  # For example, to install project dependencies and perform other setup tasks, run:
  #
  #     $ mix setup
  #
  # See the documentation for `Mix` for more info on aliases.
  defp aliases do
    [
      setup: ["deps.get", "ecto.setup"],
      "ecto.setup": ["ecto.create", "ecto.migrate", "run priv/repo/seeds.exs"],
      "ecto.reset": ["ecto.drop", "ecto.setup"],
      test: ["ecto.create --quiet", "ecto.migrate --quiet", "test"],
      "coveralls.github": ["ecto.create --quiet", "ecto.migrate --quiet", "coveralls.github"]
    ]
  end

  defp get_version do
    case System.get_env("VERSION", "") do
      "" -> get_version_from_file()
      version -> version
    end
  end

  # Dependabot's hex file fetcher only pulls mix.exs, mix.lock, subapp mixfiles and paths
  # referenced by Code.eval_file/Code.require_file.
  # get_version_from_file/0 reads VERSION, so the reference below is what makes Dependabot fetch it.
  # Do not delete.
  #
  # Code.eval_file("VERSION")
  defp get_version_from_file do
    __DIR__ |> Path.join("VERSION") |> File.read!() |> String.trim()
  end
end
