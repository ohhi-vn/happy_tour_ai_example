defmodule HappyTourWeb.TourGuide.FormLive do
  use HappyTourWeb, :live_view

  alias HappyTour.Suppliers

  require Logger

  def mount(%{"id" => tour_guide_id}, _session, socket) do
    tour_guide = Suppliers.get_tour_guide_by_id!(tour_guide_id, load: [:trips])

    form =
      Suppliers.form_to_update_tour_guide(tour_guide)
      |> AshPhoenix.Form.ensure_can_submit!()

    socket =
      socket
      |> assign(:form, to_form(form))
      |> assign(:page_title, "Update Tour Guide")

    {:ok, socket}
  end

  def mount(_params, _session, socket) do
    form =
      Suppliers.form_to_create_tour_guide()
      |> AshPhoenix.Form.ensure_can_submit!()

    Logger.debug("Form created, #{inspect(form)}")

    socket =
      socket
      |> assign(:form, to_form(form))
      |> assign(:page_title, "New Tour Guide")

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

  def handle_event("add-trip", _params, socket) do
    socket =
      update(socket, :form, fn form ->
        AshPhoenix.Form.add_form(form, :trips)
      end)

    {:noreply, socket}
  end

  def handle_event("remove-trip", %{"path" => path}, socket) do
    socket =
      update(socket, :form, fn form ->
        AshPhoenix.Form.remove_form(form, path)
      end)

    {:noreply, socket}
  end

  def handle_event("reorder-trips", %{"order" => order}, socket) do
    socket =
      update(socket, :form, fn form ->
        AshPhoenix.Form.sort_forms(form, [:trips], order)
      end)

    {:noreply, socket}
  end

  def trip_inputs(assigns) do
    ~H"""
    <.h2>Trips</.h2>

    <table class="w-full">
      <thead class="border-b border-zinc-100">
        <tr>
          <th class="text-left font-medium text-sm pb-1 px-3" colspan="2">Trip</th>
          <th class="text-left font-medium text-sm pb-1 px-3" colspan="2">Description</th>
          <th class="text-left font-medium text-sm pb-1 px-3">Price</th>
        </tr>
      </thead>
      <tbody phx-hook="roomSort" id="roomSort">
        <.inputs_for :let={trip_form} field={@form[:trips]}>
          <tr>
            <td class="px-3" colspan="2">
              <label for={trip_form[:trip].id} class="hidden">Trip</label>
              <.input field={trip_form[:trip]} />
            </td>
            <td class="px-3" colspan="2">
              <label for={trip_form[:description].id} class="hidden">Description</label>
              <.input field={trip_form[:description]} />
            </td>
            <td class="px-3">
              <label for={trip_form[:price].id} class="hidden">Price</label>
              <.input field={trip_form[:price]} />
            </td>


            <td class="w-12">
              <.button_link
                phx-click="remove-trip"
                phx-value-path={trip_form.name}
                kind="error"
                size="xs"
                inverse
              >
                <span class="hidden">Delete</span>
                <.icon name="hero-trash" class="size-5" />
              </.button_link>
            </td>
          </tr>
        </.inputs_for>
      </tbody>
    </table>

    <.button_link phx-click="add-trip" kind="primary" size="sm" inverse>
      Add Trip
    </.button_link>
    """
  end
end
