defmodule HappyTourWeb.Restaurant.FormLive do
  use HappyTourWeb, :live_view

  use Namespace, Suppliers

  require Logger

  def mount(%{"id" => restaurant_id}, _session, socket) do
    restaurant = Suppliers.get_restaurant_by_id!(restaurant_id, load: [])

    form =
      Suppliers.form_to_update_restaurant(restaurant)
      |> AshPhoenix.Form.ensure_can_submit!()

    socket =
      socket
      |> assign(:form, to_form(form))
      |> assign(:page_title, "Update Restaurant")

    {:ok, socket}
  end

  def mount(_params, _session, socket) do
    form =
      Suppliers.form_to_create_restaurant()
      |> AshPhoenix.Form.ensure_can_submit!()

    Logger.debug("Form created, #{inspect(form)}")

    socket =
      socket
      |> assign(:form, to_form(form))
      |> assign(:page_title, "New Restaurant")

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
      {:ok, restaurant} ->
        socket =
          socket
          |> put_flash(:info, "Restaurant #{restaurant.name} saved successfully")
          |> push_navigate(to: ~p"/")

        {:noreply, socket}

      {:error, form} ->
        Logger.error("Could not save restaurant data, #{inspect(form)}")

        socket =
          socket
          |> put_flash(:error, "Could not save restaurant data")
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
