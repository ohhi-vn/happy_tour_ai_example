defmodule HappyTourWeb.TourRoutes.Route.FormLive do
  use HappyTourWeb, :live_view

  alias HappyTour.TourRoutes

  require Logger

  def mount(%{"id" => route_id}, _session, socket) do
    route = TourRoutes.get_route_by_id!(route_id, load: [:attractions])

    form =
      TourRoutes.form_to_update_route(route)
      |> AshPhoenix.Form.ensure_can_submit!()

    search_form = to_form(%{"query" => ""})

    socket =
      socket
      |> assign(:form, to_form(form))
      |> assign(:attractions, route.attractions)
      |> assign(:page_title, "Update Route")
      |> assign(search_form: search_form)
      |> assign(:search_results, [])

    {:ok, socket}
  end

  def mount(_params, _session, socket) do
    form =
      TourRoutes.form_to_create_route()
      |> AshPhoenix.Form.ensure_can_submit!()

    Logger.debug("Form created, #{inspect(form)}")

    search_form = to_form(%{"query" => ""})

    socket =
      socket
      |> assign(:form, to_form(form))
      |> assign(:attractions, [])
      |> assign(:page_title, "New Route")
      |> assign(search_form: search_form)
      |> assign(:search_results, [])

    {:ok, socket}
  end

  def handle_event("validate", %{"form" => form_data}, socket) do
    socket =
      update(socket, :form, fn form ->
        AshPhoenix.Form.validate(form, form_data)
      end)

    {:noreply, socket}
  end

  def handle_event("save", %{"form" => form_data}, socket) do
    case AshPhoenix.Form.submit(socket.assigns.form, params: form_data) do
      {:ok, route} ->
        Logger.info("Route #{route.name} with id #{route.id} saved successfully")

        socket.assigns.attractions
        |> Enum.each(fn attraction ->
          case TourRoutes.create_route_attraction(%{
                 route_id: route.id,
                 attraction_id: attraction.id
               }) do
            {:ok, _route_attraction} ->
              Logger.info("Route #{route.name} with id #{route.id} saved successfully")

            {:error, error} ->
              Logger.error("Could not save route data, #{inspect(error)}")
          end
        end)

        socket =
          socket
          |> put_flash(:info, "Route #{route.name} saved successfully")
          |> push_navigate(to: "/tours/routes/list")

        {:noreply, socket}

      {:error, form} ->
        Logger.error("Could not save route data, #{inspect(form)}")

        socket =
          socket
          |> put_flash(:error, "Could not save route data")
          |> assign(:form, form)

        {:noreply, socket}
    end
  end

  def handle_event("add_attraction", %{"id" => id} = _params, socket) do
    attraction = TourRoutes.get_attraction_by_id!(id)

    attractions =
      (socket.assigns.attractions ++ [attraction])
      |> Enum.uniq()

    {:noreply, assign(socket, :attractions, attractions)}
  end

  def handle_event("remove_attraction", %{"id" => id} = _params, socket) do
    attractions =
      socket.assigns.attractions
      |> Enum.reject(&(&1.id == id))

    {:noreply, assign(socket, :attractions, attractions)}
  end

  def handle_event("submit_search", %{"query" => name}, socket) do
    IO.inspect("Submitted search: #{name}")

    attractions =
      if String.length(name) >= 3 do
        result =
          TourRoutes.search_attractions!(name)

        existed_id =
          socket.assigns.attractions
          |> Enum.map(& &1.id)

        result.results
        |> Enum.reject(fn attraction ->
          attraction.id in existed_id
        end)
      else
        []
      end

    {:noreply, assign(socket, :search_results, attractions)}
  end
end
