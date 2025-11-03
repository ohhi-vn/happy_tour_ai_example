defmodule Namespace do
  @moduledoc """
    This module provides a way to define a namespace for a set of modules.
    It can be used to define a set of modules that share a common prefix.

    This version only support for native atom not a alias.

    # usage
    ```
    use Namespace, DataSpace
    ```
  """

  defmacro __using__(namespace) do
    Namespace.get(Macro.expand_once(namespace, __ENV__))
  end

  def get(Suppliers) do
    quote do
      alias HappyTour.Suppliers
      alias Suppliers.Hotel
      alias Suppliers.HotelRoom
      alias Suppliers.Transport
      alias Suppliers.TransportRoute
      alias Suppliers.TourGuide
      alias Suppliers.Restaurant
      alias Suppliers.Estimator
      alias Suppliers.Calculator
      alias Suppliers.TourGuideTrip
    end
  end

  def get(Operations) do
    quote do
      alias HappyTour.Operations
    end
  end

  def get(AiAgents) do
    quote do
      alias HappyTour.AiAgents
      alias AiAgents.FunctionWrapper
      alias FunctionWrapper.SupplierWrapper
      alias AiAgents.ExtractLocation
      alias AiAgents.ExtractPickupAirport
      alias AiAgents.ExtractAttractions
      alias AiAgents.ExtractHotelInfo
      alias AiAgents.TourRequest
    end
  end

  def get(TourRoutes) do
    quote do
      alias HappyTour.TourRoutes
      alias TourRoutes.RouteAttraction
      alias TourRoutes.Attraction
      alias TourRoutes.Route
      alias TourRoutes.Location
    end
  end

  def get(TourMaker) do
    quote do
      alias HappyTour.TourMaker
      alias TourMaker.Steps
    end
  end
end
