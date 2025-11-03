defmodule HappyTourWeb.Router do
  use HappyTourWeb, :router

  import Oban.Web.Router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {HappyTourWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :mcp do
    plug AshAuthentication.Strategy.ApiKey.Plug,
      # Use `required?: false` to allow unauthenticated
      # users to connect, for example if some tools
      # are publicly accessible.
      required?: false
  end

  scope "/mcp" do
    forward "/", AshAi.Mcp.Router,
      tools: [
        :list,
        :of,
        :tools
      ],
      protocol_version_statement: "2024-11-05",
      otp_app: :happy_tour
  end

  scope "/", HappyTourWeb do
    pipe_through :browser

    get "/", PageController, :home
  end

  scope "/suppliers", HappyTourWeb do
    pipe_through :browser

    live "/hotels/new", Hotel.FormLive
    live "/hotels/update/:id", Hotel.FormLive
    live "/hotels/list", Hotel.ListLive
    live "/transports/new", Transport.FormLive
    live "/transports/update/:id", Transport.FormLive
    live "/transports/list", Transport.ListLive
    live "/restaurants/new", Restaurant.FormLive
    live "/restaurants/update/:id", Restaurant.FormLive
    live "/restaurants/list", Restaurant.ListLive
    live "/tour_guides/new", TourGuide.FormLive
    live "/tour_guides/update/:id", TourGuide.FormLive
    live "/tour_guides/list", TourGuide.ListLive
  end

  scope "/tours", HappyTourWeb do
    pipe_through :browser

    live "/locations/new", TourRoutes.Location.FormLive
    live "/locations/update/:id", TourRoutes.Location.FormLive
    live "/locations/list", TourRoutes.Location.ListLive

    live "/attractions/new", TourRoutes.Attraction.FormLive
    live "/attractions/update/:id", TourRoutes.Attraction.FormLive
    live "/attractions/list", TourRoutes.Attraction.ListLive

    live "/routes/new", TourRoutes.Route.FormLive
    live "/routes/update/:id", TourRoutes.Route.FormLive
    live "/routes/list", TourRoutes.Route.ListLive
  end

  scope "/chat", HappyTourWeb do
    pipe_through :browser

    live "/", ChatLive
    live "/:conversation_id", ChatLive
  end

  scope "/aiagents", HappyTourWeb do
    pipe_through :browser

    live "/extract", AiAgents.RequestLive
  end

  # Other scopes may use custom stacks.
  # scope "/api", HappyTourWeb do
  #   pipe_through :api
  # end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:happy_tour, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: HappyTourWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end

    scope "/" do
      pipe_through :browser

      oban_dashboard("/oban")
    end
  end
end
