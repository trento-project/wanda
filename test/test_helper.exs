# SPDX-FileCopyrightText: SUSE LLC
# SPDX-License-Identifier: GPL-3.0-or-later

Mox.defmock(Wanda.Messaging.Adapters.Mock, for: Wanda.Messaging.Adapters.Behaviour)
Application.put_env(:wanda, :messaging, adapter: Wanda.Messaging.Adapters.Mock)

Mox.defmock(Wanda.Executions.ServerMock, for: Wanda.Executions.ServerBehaviour)
Mox.defmock(Wanda.Operations.ServerMock, for: Wanda.Operations.ServerBehaviour)

Application.put_env(:wanda, Wanda.Policy,
  execution_server_impl: Wanda.Executions.ServerMock,
  operation_server_impl: Wanda.Operations.ServerMock
)

Mox.defmock(GenRMQ.Processor.Mock, for: GenRMQ.Processor)

Mox.defmock(Wanda.Support.DateService.Mock, for: Wanda.Support.DateService)

Mox.defmock(WandaWeb.Auth.Client.AuthClientMock, for: WandaWeb.Auth.Client.AuthClient)
Application.put_env(:wanda, :auth_client, WandaWeb.Auth.Client.AuthClientMock)

Mox.defmock(Wanda.Support.HttpClient.Mock, for: Wanda.Support.HttpClient)
Application.put_env(:wanda, :http_client, Wanda.Support.HttpClient.Mock)

ExUnit.start(capture_log: true)
Faker.start()

Ecto.Adapters.SQL.Sandbox.mode(Wanda.Repo, :manual)
