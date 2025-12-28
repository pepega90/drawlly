defmodule Drawlly.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      DrawllyWeb.Telemetry,
      Drawlly.Repo,
      {DNSCluster, query: Application.get_env(:drawlly, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: Drawlly.PubSub},
      # Start a worker by calling: Drawlly.Worker.start_link(arg)
      # {Drawlly.Worker, arg},
      # Start to serve requests, typically the last entry
      Drawlly.InMemoryDB,
      DrawllyWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: Drawlly.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    DrawllyWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
