defmodule HappyTourWeb.TourRoutes.Attraction.FormLive do
  use HappyTourWeb, :live_view

  use Namespace, TourRoutes

  require Logger

  def mount(%{"id" => attraction_id}, _session, socket) do
    attraction = TourRoutes.get_attraction_by_id!(attraction_id, load: [])

    form =
      TourRoutes.form_to_update_attraction(attraction)
      |> AshPhoenix.Form.ensure_can_submit!()

    socket =
      socket
      |> assign(:form, to_form(form))
      |> assign(:page_title, "Update Attraction")

    {:ok, socket}
  end

  def mount(_params, _session, socket) do
    form =
      TourRoutes.form_to_create_attraction()
      |> AshPhoenix.Form.ensure_can_submit!()

    Logger.debug("Form created, #{inspect(form)}")

    socket =
      socket
      |> assign(:form, to_form(form))
      |> assign(:page_title, "New Attraction")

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
      {:ok, attraction} ->
        socket =
          socket
          |> put_flash(:info, "Attraction #{attraction.name} saved successfully")
          |> push_navigate(to: ~p"/")

        {:noreply, socket}

      {:error, form} ->
        Logger.error("Could not save attraction data, #{inspect(form)}")

        socket =
          socket
          |> put_flash(:error, "Could not save attraction data")
          |> assign(:form, form)

        {:noreply, socket}
    end
  end
end
