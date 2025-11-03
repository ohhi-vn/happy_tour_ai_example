defmodule HappyTourWeb.TourRoutes.Location.FormLive do
  use HappyTourWeb, :live_view

  use Namespace, TourRoutes

  require Logger

  def mount(%{"id" => location_id}, _session, socket) do
    location = TourRoutes.get_location_by_id!(location_id, load: [])

    form =
      TourRoutes.form_to_update_location(location)
      |> AshPhoenix.Form.ensure_can_submit!()

    socket =
      socket
      |> assign(:form, to_form(form))
      |> assign(:page_title, "Update Location")

    {:ok, socket}
  end

  def mount(_params, _session, socket) do
    form =
      TourRoutes.form_to_create_location()
      |> AshPhoenix.Form.ensure_can_submit!()

    Logger.debug("Form created, #{inspect(form)}")

    socket =
      socket
      |> assign(:form, to_form(form))
      |> assign(:page_title, "New Location")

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
      {:ok, location} ->
        socket =
          socket
          |> put_flash(:info, "Location #{location.name} saved successfully")
          |> push_navigate(to: ~p"/")

        {:noreply, socket}

      {:error, form} ->
        Logger.error("Could not save location data, #{inspect(form)}")

        socket =
          socket
          |> put_flash(:error, "Could not save location data")
          |> assign(:form, form)

        {:noreply, socket}
    end
  end
end
