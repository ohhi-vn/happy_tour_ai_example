defmodule HappyTourWeb.Tours.RequestNewTour do
  use HappyTourWeb, :live_view

  use Namespace, Operations
  use Namespace, Suppliers

  require Logger

  def mount(%{"user_id" => user_id} = _params, _session, socket) do
    Suppliers.create_hotel!(%{})

    Logger.debug("Request new tour")

    socket =
      socket
      |> assign(:page_title, "New Tour Guide")
      |> assign(:user_id, user_id)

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
      {:ok, tour_guide} ->
        socket =
          socket
          |> put_flash(:info, "Tour Guide #{tour_guide.name} saved successfully")
          |> push_navigate(to: ~p"/")

        {:noreply, socket}

      {:error, form} ->
        Logger.error("Could not save tour guide data, #{inspect(form)}")

        socket =
          socket
          |> put_flash(:error, "Could not save tour guide data")
          |> assign(:form, form)

        {:noreply, socket}
    end
  end

  def handle_event("add-room", _params, socket) do
    socket =
      update(socket, :form, fn form ->
        AshPhoenix.Form.add_form(form, :hotel_rooms)
      end)

    {:noreply, socket}
  end

  def handle_event("remove-room", %{"path" => path}, socket) do
    socket =
      update(socket, :form, fn form ->
        AshPhoenix.Form.remove_form(form, path)
      end)

    {:noreply, socket}
  end

  def handle_event("reorder-rooms", %{"order" => order}, socket) do
    socket =
      update(socket, :form, fn form ->
        AshPhoenix.Form.sort_forms(form, [:hotel_rooms], order)
      end)

    {:noreply, socket}
  end
end
