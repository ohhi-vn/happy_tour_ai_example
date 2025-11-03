defmodule HappyTour.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      HappyTourWeb.Telemetry,
      HappyTour.Repo,
      {DNSCluster, query: Application.get_env(:happy_tour, :dns_cluster_query) || :ignore},
      {Oban,
       AshOban.config(
         Application.fetch_env!(:happy_tour, :ash_domains),
         Application.fetch_env!(:happy_tour, Oban)
       )},
      {Phoenix.PubSub, name: HappyTour.PubSub},
      # Start a worker by calling: HappyTour.Worker.start_link(arg)
      # {HappyTour.Worker, arg},
      # Start to serve requests, typically the last entry
      HappyTourWeb.Endpoint,
      {AshAuthentication.Supervisor, [otp_app: :happy_tour]}
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: HappyTour.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    HappyTourWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
