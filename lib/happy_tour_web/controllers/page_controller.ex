defmodule HappyTourWeb.PageController do
  use HappyTourWeb, :controller

  def home(conn, _params) do
    stats =
    Map.merge(HappyTour.Suppliers.count_all_resources(), HappyTour.TourRoutes.count_all_resources())
    render(conn, :home, stats: stats)
  end
end
