defmodule DrawllyWeb.Live.Index do
  use DrawllyWeb, :live_view
  alias Drawlly.InMemoryDB

  @impl true
  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-gray-100 p-4">
      <div class="max-w-7xl mx-auto">
        <!-- Word Selection Modal -->
        <%= if @show_word_modal do %>
          <div class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 p-4">
            <div class="bg-white rounded-xl shadow-2xl max-w-md w-full p-6">
              <div class="flex justify-between items-center mb-4">
                <h2 class="text-2xl font-bold text-gray-800">Select a Word to Draw</h2>
                
                <button
                  phx-click="close_word_modal"
                  class="text-gray-500 hover:text-gray-700 text-xl"
                >
                  &times;
                </button>
              </div>
              
              <p class="text-gray-600 mb-6">
                You are the drawer! Choose one word from the list below:
              </p>
              
              <div class="grid grid-cols-2 gap-3 mb-6">
                <button
                  :for={word <- @available_words}
                  phx-click="select_word"
                  phx-value-word={word}
                  class="bg-blue-50 hover:bg-blue-100 border-2 border-blue-200 rounded-lg p-4 text-center transition-all hover:scale-[1.02] hover:shadow-md"
                >
                  <p class="text-lg font-bold text-blue-800">{String.upcase(word)}</p>
                </button>
              </div>
              
              <div class="text-sm text-gray-500 italic">
                Once you select a word, the timer will start automatically.
              </div>
            </div>
          </div>
        <% end %>
        <!-- Header -->
        <header class="flex flex-col md:flex-row justify-between items-center mb-6">
          <h1 class="text-3xl font-bold text-blue-600 mb-4 md:mb-0">
            <i class="fas fa-paint-brush mr-2"></i>Gartic.io Clone
          </h1>
          
          <div class="flex items-center space-x-4">
            <div class="bg-white rounded-lg px-4 py-2 shadow">
              <span class="text-gray-600">Players:</span>
              <span class="font-bold ml-2">{length(@list_user)}</span>
            </div>
            
            <button
              phx-click="clear_canvas"
              class="bg-red-500 hover:bg-red-600 text-white px-4 py-2 rounded-lg shadow transition"
            >
              <i class="fas fa-trash mr-2"></i>Clear Canvas
            </button>
            <button
              phx-click="clear_player"
              class="bg-green-500 hover:bg-green-600 text-white px-4 py-2 rounded-lg shadow transition"
            >
              <i class="fas fa-download mr-2"></i>Clear Player
            </button>
            <button
              phx-click="random_drawer"
              class="bg-green-500 hover:bg-green-600 text-white px-4 py-2 rounded-lg shadow transition"
            >
              <i class="fas fa-download mr-2"></i>Get Drawer Player
            </button>
            <button
              phx-click="random_word"
              class="bg-green-500 hover:bg-green-600 text-white px-4 py-2 rounded-lg shadow transition"
            >
              <i class="fas fa-download mr-2"></i>Get Word
            </button>
          </div>
        </header>
        <!-- Announcement Overlay -->
        <%= if @show_announcement do %>
          <div class="fixed inset-0 flex items-center justify-center z-40 pointer-events-none">
            <div class="bg-blue-600 text-white rounded-xl p-6 shadow-2xl max-w-md mx-4 animate-fade-in pointer-events-auto">
              <div class="flex items-center mb-3">
                <i class="fas fa-paint-brush text-2xl mr-3"></i>
                <h3 class="text-xl font-bold">{@announcement_title}</h3>
              </div>
              
              <p class="text-blue-100">{@announcement_message}</p>
            </div>
          </div>
        <% end %>
        
        <div class="flex flex-col lg:flex-row gap-6">
          <!-- Left Panel - Game Info and Chat -->
          <div class="lg:w-1/4 flex flex-col gap-6">
            <!-- Game Info Card -->
            <div class="bg-white rounded-xl shadow-lg p-5">
              <h2 class="text-xl font-bold text-gray-800 mb-4">Game Info</h2>
              
              <div class="mb-4">
                <div class="flex items-center mb-2">
                  <div class="w-3 h-3 rounded-full bg-blue-500 mr-2"></div>
                  
                  <span class="font-medium">
                    Drawer is {if @current_drawer != nil, do: @current_drawer.username, else: "..."}
                  </span>
                </div>
                
                <p class="text-gray-600 mb-4">Draw the word below for others to guess</p>
                
                <%= if (@current_drawer != nil) and (@word != nil) and (@current_user.id == @current_drawer.id) do %>
                  <div class="bg-blue-50 border border-blue-200 rounded-lg p-4 text-center">
                    <p class="text-sm text-blue-700 mb-1">Word to draw:</p>
                    
                    <p class="text-2xl font-bold text-blue-800">
                      {if @word != nil, do: @word |> String.upcase(), else: ""}
                    </p>
                  </div>
                <% end %>
                <!-- Timer Status -->
                <%= if @round_over do %>
                  <div class="bg-yellow-50 border border-yellow-200 rounded-lg p-3 text-center mt-3">
                    <p class="text-sm text-yellow-700">
                      <i class="fas fa-redo mr-1"></i> Round ended! Selecting next drawer...
                    </p>
                  </div>
                <% end %>
              </div>
              
              <div class="border-t pt-4">
                <div class="flex justify-between items-center mb-2">
                  <p class="text-gray-600 font-medium">Time remaining</p>
                   <span class="text-sm font-semibold text-gray-700">{@time_left}s</span>
                </div>
                
                <div class="w-full h-4 bg-gray-200 rounded-full overflow-hidden">
                  <div
                    class={[
                      "h-full rounded-full transition-all duration-1000 ease-linear",
                      @time_left > 20 && "bg-green-500",
                      @time_left <= 20 && @time_left > 10 && "bg-yellow-400",
                      @time_left <= 10 && "bg-red-500 animate-pulse"
                    ]}
                    style={"width: #{progress_percent(@time_left, @time_total)}%"}
                  >
                  </div>
                </div>
              </div>
            </div>
            <!-- Chat Section -->
            <div class="bg-white rounded-xl shadow-lg flex flex-col h-96">
              <div class="p-4 border-b">
                <h2 class="text-xl font-bold text-gray-800">Chat</h2>
              </div>
              
              <div class="flex-grow overflow-y-auto p-4 space-y-3">
                <%= for msg <- @list_messages do %>
                  <%!-- <%= if msg.type == :correct_guess do %>
                    <!-- Correct guess announcement -->
                    <div class="bg-gradient-to-r from-green-100 to-green-50 border border-green-200 rounded-lg p-3 mb-3">
                      <div class="flex items-center">
                        <div class="w-8 h-8 rounded-full bg-green-500 flex items-center justify-center text-white mr-2">
                          <i class="fas fa-trophy text-sm"></i>
                        </div>

                        <div>
                          <p class="font-bold text-green-800">🎉 CORRECT GUESS! 🎉</p>

                          <p class="text-green-700">
                            <span class="font-semibold">{msg.sender.username}</span> guessed the word!
                          </p>
                        </div>
                      </div>
                    </div> --%>
                  <%!-- <% else %> --%>
                  <!-- Regular chat message -->
                  <div class="chat-message drawer p-3 rounded-lg">
                    <%= if msg.content == @word do %>
                      <p class="text-green-700">
                        <span class="font-semibold">{msg.sender.username}</span> guessed the word!
                      </p>
                    <% else %>
                      <p class="font-medium text-blue-700">{msg.sender.username}</p>
                    <% end %>
                    
                    <p>
                      {if msg.content == @word,
                        do: "",
                        else: msg.content}
                    </p>
                  </div>
                   <%!-- <% end %> --%>
                <% end %>
              </div>
              
              <div class="p-4 border-t">
                <form phx-hook="ChatForm" id="chat-form" class="flex">
                  <input
                    id="chat-input"
                    type="text"
                    placeholder="Type your guess..."
                    class="flex-grow border border-gray-300 rounded-l-lg px-4 py-2 focus:outline-none focus:ring-2 focus:ring-blue-500"
                    name="msg"
                    disabled={@round_over}
                  />
                  <button
                    class={[
                      "px-4 py-2 rounded-r-lg transition",
                      if @round_over do
                        "bg-gray-400 cursor-not-allowed"
                      else
                        "bg-blue-600 hover:bg-blue-700 text-white"
                      end
                    ]}
                    disabled={@round_over}
                  >
                    <i class="fas fa-paper-plane"></i>
                  </button>
                </form>
              </div>
            </div>
          </div>
          <!-- Main Drawing Area -->
          <div class="lg:w-2/4">
            <div class="bg-white rounded-xl shadow-lg p-4">
              <!-- Announcement overlay for drawer selecting -->
              <%= if @drawer_selecting_word do %>
                <div class="absolute inset-0 flex items-center justify-center z-30">
                  <div class="bg-black bg-opacity-80 text-white rounded-xl p-8 max-w-lg mx-4 text-center">
                    <div class="inline-block p-4 bg-yellow-500 rounded-full mb-4">
                      <i class="fas fa-clock text-3xl"></i>
                    </div>
                    
                    <h3 class="text-2xl font-bold mb-2">Drawer is selecting a word</h3>
                    
                    <p class="text-gray-300">Please wait while the drawer chooses what to draw...</p>
                    
                    <div class="mt-4"><i class="fas fa-spinner fa-spin text-xl"></i></div>
                  </div>
                </div>
              <% end %>
              <!-- Canvas Container -->
              <div class="border-2 border-gray-300 rounded-lg overflow-hidden mb-4 relative">
                {inspect(@guessed)}
                <%= if @guessed  do %>
                  <div class="w-full h-[500px] bg-white relative flex flex-col items-center justify-center">
                    <div class="bg-gradient-to-r from-blue-500 to-purple-500 text-white rounded-xl p-8 max-w-lg text-center">
                      <div class="inline-block p-4 bg-white bg-opacity-20 rounded-full mb-4">
                        <i class="fas fa-flag-checkered text-3xl"></i>
                      </div>
                      
                      <h2 class="text-3xl font-bold mb-2">
                        <%= if @time_left == 0 do %>
                          ⏰ Time's Up!
                        <% else %>
                          🎉 Game Over!
                        <% end %>
                      </h2>
                      
                      <p class="text-xl mb-4">The word was:</p>
                      
                      <div class="bg-white text-blue-700 rounded-lg p-4 inline-block mb-6">
                        <p class="text-4xl font-bold">{String.upcase(@word)}</p>
                      </div>
                      
                      <p class="text-blue-100 mb-2">Waiting for next round...</p>
                    </div>
                  </div>
                <% else %>
                  <div
                    id={@client_id}
                    class="w-full h-[500px] bg-white relative"
                    phx-hook="WhiteboardHook"
                    data-client-id={@client_id}
                    phx-update="ignore"
                  >
                    <!-- Add a full-size overlay div to ensure cursor covers entire area -->
                    <div
                      class="absolute inset-0 cursor-crosshair z-10"
                      style="touch-action: none; pointer-events: none;"
                    >
                    </div>
                    
                    <canvas
                      id="whiteboard-canvas"
                      class="w-full h-full block absolute inset-0 cursor-crosshair"
                      style="touch-action: none;"
                    >
                    </canvas>
                    <!-- Transparent overlay when drawer is selecting -->
                    <%= if @drawer_selecting_word do %>
                      <div class="absolute inset-0 bg-black bg-opacity-30 z-20"></div>
                    <% end %>
                  </div>
                <% end %>
              </div>
              <!-- Drawing Tools -->
              <div class="flex flex-wrap justify-between items-center gap-4 mb-4">
                <!-- Brush Size -->
                <div class="flex items-center">
                  <span class="text-gray-700 mr-3">Brush Size:</span>
                  <input
                    id="brush-size"
                    type="range"
                    min="1"
                    max="50"
                    value="5"
                    class="w-32 mr-3"
                    disabled={@drawer_selecting_word or @guessed}
                  />
                  <div
                    id="brushPreview"
                    class="brush-preview"
                    style="width: 25px; height: 25px; color: #000;"
                  >
                  </div>
                </div>
                <!-- Drawing Tools -->
                <div class="flex space-x-2">
                  <button
                    class="tool-btn active p-3 rounded-lg bg-gray-100 hover:bg-gray-200 transition"
                    disabled={@drawer_selecting_word or @guessed}
                  >
                    <i class="fas fa-paint-brush"></i>
                  </button>
                  <button
                    class="tool-btn p-3 rounded-lg bg-gray-100 hover:bg-gray-200 transition"
                    disabled={@drawer_selecting_word or @guessed}
                  >
                    <i class="fas fa-eraser"></i>
                  </button>
                  <button
                    class="tool-btn p-3 rounded-lg bg-gray-100 hover:bg-gray-200 transition"
                    disabled={@drawer_selecting_word or @guessed}
                  >
                    <i class="fas fa-fill-drip"></i>
                  </button>
                </div>
              </div>
              <!-- Color Palette -->
              <div class="mb-4">
                <h3 class="text-gray-700 mb-2">Colors:</h3>
                
                <div class="flex flex-wrap gap-3">
                  <div
                    class="color-option active w-10 h-10 rounded-full cursor-pointer border-2 border-gray-300"
                    style="background-color: #000000;"
                    style={
                      if @drawer_selecting_word or @guessed, do: "pointer-events: none; opacity: 0.5;"
                    }
                  >
                  </div>
                  
                  <div
                    class="color-option w-10 h-10 rounded-full cursor-pointer border-2 border-gray-300"
                    style="background-color: #FF3B30;"
                    style={
                      if @drawer_selecting_word or @guessed, do: "pointer-events: none; opacity: 0.5;"
                    }
                  >
                  </div>
                  
                  <div
                    class="color-option w-10 h-10 rounded-full cursor-pointer border-2 border-gray-300"
                    style="background-color: #4CD964;"
                    style={
                      if @drawer_selecting_word or @guessed, do: "pointer-events: none; opacity: 0.5;"
                    }
                  >
                  </div>
                  
                  <div
                    class="color-option w-10 h-10 rounded-full cursor-pointer border-2 border-gray-300"
                    style="background-color: #007AFF;"
                    style={
                      if @drawer_selecting_word or @guessed, do: "pointer-events: none; opacity: 0.5;"
                    }
                  >
                  </div>
                  
                  <div
                    class="color-option w-10 h-10 rounded-full cursor-pointer border-2 border-gray-300"
                    style="background-color: #FFCC00;"
                    style={
                      if @drawer_selecting_word or @guessed, do: "pointer-events: none; opacity: 0.5;"
                    }
                  >
                  </div>
                  
                  <div
                    class="color-option w-10 h-10 rounded-full cursor-pointer border-2 border-gray-300"
                    style="background-color: #5856D6;"
                    style={
                      if @drawer_selecting_word or @guessed, do: "pointer-events: none; opacity: 0.5;"
                    }
                  >
                  </div>
                  
                  <div
                    class="color-option w-10 h-10 rounded-full cursor-pointer border-2 border-gray-300"
                    style="background-color: #FF9500;"
                    style={
                      if @drawer_selecting_word or @guessed, do: "pointer-events: none; opacity: 0.5;"
                    }
                  >
                  </div>
                  
                  <div
                    class="color-option w-10 h-10 rounded-full cursor-pointer border-2 border-gray-300"
                    style="background-color: #8E8E93;"
                    style={
                      if @drawer_selecting_word or @guessed, do: "pointer-events: none; opacity: 0.5;"
                    }
                  >
                  </div>
                  
                  <div
                    class="color-option w-10 h-10 rounded-full cursor-pointer border-2 border-gray-300"
                    style="background-color: #FFFFFF; border: 2px solid #ccc;"
                    style={
                      if @drawer_selecting_word or @guessed, do: "pointer-events: none; opacity: 0.5;"
                    }
                  >
                  </div>
                  
                  <input
                    type="color"
                    id="brush-color"
                    value="#111827"
                    class="w-10 h-10 cursor-pointer rounded-full border-2 border-gray-300 overflow-hidden"
                    disabled={@drawer_selecting_word or @guessed}
                  />
                </div>
              </div>
            </div>
          </div>
          <!-- Right Panel - Player List and Game Controls -->
          <div class="lg:w-1/4 flex flex-col gap-6">
            <div class="bg-white rounded-xl shadow-lg p-5">
              <h2 class="text-xl font-bold text-gray-800 mb-4">
                Players (<span id="player-count">{length(@list_user)}</span>/8)
              </h2>
              
              <ul id="players-list" class="space-y-3">
                <li :for={user <- @list_user} class="flex items-center p-3 bg-blue-50 rounded-lg">
                  <div class="w-10 h-10 rounded-full bg-blue-500 flex items-center justify-center text-white font-bold mr-3">
                    <i class="fas fa-paint-brush"></i>
                  </div>
                  
                  <div>
                    <p class="font-bold text-blue-700">
                      {user.username} {if user.is_draw, do: "Drawer", else: ""}
                    </p>
                  </div>
                  
                  <div class="ml-auto font-bold text-blue-700">{user.score}</div>
                </li>
              </ul>
            </div>
            <!-- Instructions -->
            <div class="bg-white rounded-xl shadow-lg p-5">
              <h2 class="text-xl font-bold text-gray-800 mb-4">How to Play</h2>
              
              <ul class="space-y-2 text-gray-600">
                <li class="flex items-start">
                  <i class="fas fa-paint-brush text-blue-500 mt-1 mr-2"></i>
                  <span>Draw the word shown in the Game Info panel</span>
                </li>
                
                <li class="flex items-start">
                  <i class="fas fa-mouse-pointer text-blue-500 mt-1 mr-2"></i>
                  <span>Select colors and brush sizes from the tools</span>
                </li>
                
                <li class="flex items-start">
                  <i class="fas fa-eraser text-blue-500 mt-1 mr-2"></i>
                  <span>Use the eraser to correct mistakes</span>
                </li>
                
                <li class="flex items-start">
                  <i class="fas fa-comment text-blue-500 mt-1 mr-2"></i>
                  <span>Chat with other players in the chat box</span>
                </li>
              </ul>
            </div>
          </div>
        </div>
        <!-- Footer -->
        <footer class="mt-8 text-center text-gray-500 text-sm">
          <p>
            Gartic.io Clone - A simple drawing and guessing game demo. Not affiliated with the official Gartic.io.
          </p>
        </footer>
      </div>
    </div>
    """
  end

  @impl true
  @topic "whiteboard:main"

  @list_word [
    "gajah",
    "pesawat",
    "bakso malang",
    "ayam",
    "kucing",
    "anjing",
    "mobil",
    "rumah",
    "pohon",
    "bunga"
  ]

  defmodule Messages do
    defstruct [:id, :content, :sender, :type]
  end

  def mount(%{"client_id" => client_id} = _params, _session, socket) do
    if connected?(socket) do
      Phoenix.PubSub.subscribe(Drawlly.PubSub, @topic)
    end

    socket =
      socket
      |> assign(:client_id, client_id)
      |> assign(:list_messages, [])
      |> assign(:current_user, InMemoryDB.get_user_by_client_id(client_id))
      |> assign(:topic, @topic)
      |> assign(:list_user, InMemoryDB.all_players())
      |> assign(:current_drawer, nil)
      |> assign(:time_left, 60)
      |> assign(:time_total, 60)
      |> assign(:word, nil)
      |> assign(:guessed, false)
      |> assign(:show_word_modal, false)
      |> assign(:available_words, [])
      |> assign(:drawer_selecting_word, false)
      |> assign(:round_over, false)
      |> assign(:show_announcement, false)
      |> assign(:announcement_title, "")
      |> assign(:announcement_message, "")
      |> assign(:announcement_timer_ref, nil)

    {:ok, socket}
  end

  @impl true
  def handle_params(_params, _uri, socket) do
    Phoenix.PubSub.broadcast(Drawlly.PubSub, @topic, {:info_all})
    {:noreply, socket}
  end

  # receives pushes from the browser hook
  @impl true
  def handle_event("stroke", %{"stroke" => stroke} = _payload, socket) do
    # Only allow drawing when game is active
    if !socket.assigns.guessed && !socket.assigns.drawer_selecting_word do
      payload = %{"stroke" => stroke, "client_id" => socket.assigns.client_id}

      Phoenix.PubSub.broadcast(
        Drawlly.PubSub,
        socket.assigns.topic,
        {:whiteboard_stroke, payload}
      )

      {:noreply, socket}
    else
      {:noreply, socket}
    end
  end

  def handle_event("input-msg", %{"msg" => msg}, socket) do
    new_msg = %Messages{
      id: length(socket.assigns.list_messages) + 1,
      content: msg,
      sender: socket.assigns.current_user
    }

    Phoenix.PubSub.broadcast(Drawlly.PubSub, @topic, {:new_msg, %{msg: new_msg}})
    {:noreply, socket}
  end

  def handle_event("clear_player", _, socket) do
    InMemoryDB.clear_user()
    {:noreply, socket |> assign(:list_user, InMemoryDB.all_players())}
  end

  @impl true
  def handle_event("clear_canvas", _, socket) do
    Phoenix.PubSub.broadcast(Drawlly.PubSub, socket.assigns.topic, :clear_canvas)
    {:noreply, socket}
  end

  def handle_event("random_word", _params, socket) do
    Phoenix.PubSub.broadcast(Drawlly.PubSub, @topic, {:info_word})
    {:noreply, socket}
  end

  def handle_event("random_drawer", _params, socket) do
    case InMemoryDB.has_drawer?() do
      true ->
        # Already have a drawer, just broadcast the current info
        drawer = InMemoryDB.get_current_drawer()
        Phoenix.PubSub.broadcast(Drawlly.PubSub, @topic, {:set_drawer, drawer})
        {:noreply, socket}

      false ->
        # No drawer yet, select one atomically
        drawer = InMemoryDB.try_set_random_drawer()

        if drawer do
          # Show announcement for drawer selection
          show_announcement(
            socket,
            "New Drawer Selected!",
            "#{drawer.username} is now the drawer!"
          )

          # Broadcast to all players that drawer is selecting word
          Phoenix.PubSub.broadcast(Drawlly.PubSub, @topic, {:drawer_selected, drawer})
        end

        {:noreply, socket}
    end
  end

  def handle_info({:drawer_selected, drawer}, socket) do
    # For the drawer, show word selection modal
    is_current_user_drawer = socket.assigns.current_user.id == drawer.id

    socket =
      socket
      |> assign(:current_drawer, drawer)
      |> assign(:list_user, InMemoryDB.all_players())
      |> assign(:drawer_selecting_word, true)

    if is_current_user_drawer do
      shuffled_words = Enum.take_random(@list_word, 4)

      socket =
        socket
        |> assign(:show_word_modal, true)
        |> assign(:available_words, shuffled_words)

      {:noreply, socket}
    else
      {:noreply, socket}
    end
  end

  def handle_info({:set_drawer, drawer}, socket) do
    # All clients receive the same drawer information
    is_current_user_drawer = socket.assigns.current_user.id == drawer.id

    socket =
      socket
      |> assign(:current_drawer, drawer)
      |> assign(:list_user, InMemoryDB.all_players())

    if is_current_user_drawer do
      shuffled_words = Enum.take_random(@list_word, 4)

      socket =
        socket
        |> assign(:show_word_modal, true)
        |> assign(:available_words, shuffled_words)
        |> assign(:drawer_selecting_word, true)

      {:noreply, socket}
    else
      {:noreply, socket}
    end
  end

  def handle_event("select_word", %{"word" => selected_word}, socket) do
    # Show announcement that word has been selected
    show_announcement(socket, "Word Selected!", "Drawing begins now!")

    # Broadcast the selected word to all players
    Phoenix.PubSub.broadcast(Drawlly.PubSub, @topic, {:word_selected, selected_word})

    # Close modal and update state
    socket =
      socket
      |> assign(:word, selected_word)
      |> assign(:show_word_modal, false)
      |> assign(:drawer_selecting_word, false)
      |> assign(:time_left, 60)

    {:noreply, socket}
  end

  def handle_event("close_word_modal", _, socket) do
    {:noreply, assign(socket, :show_word_modal, false)}
  end

  @impl true
  def handle_info(:tick, %{assigns: %{time_left: time_left}} = socket) do
    if time_left > 0 do
      Process.send_after(self(), :tick, 1000)
      {:noreply, socket |> assign(:time_left, time_left - 1)}
    else
      # Time's up - show the answer
      show_announcement(socket, "Time's Up!", "Round ended!")

      # Mark round as over
      socket = socket |> assign(:round_over, true) |> assign(:guessed, true)

      # Wait a moment then auto-select new drawer
      Process.send_after(self(), :select_new_drawer, 3000)

      {:noreply, socket}
    end
  end

  def handle_info({:word_selected, word}, socket) do
    # Start the timer for all players
    Process.send_after(self(), :tick, 1000)

    {:noreply,
     socket
     |> assign(:word, word)
     |> assign(:show_word_modal, false)
     |> assign(:drawer_selecting_word, false)}
  end

  def handle_info({:time_up}, socket) do
    # Show answer to all players
    {:noreply, socket |> assign(:guessed, true) |> assign(:round_over, true)}
  end

  def handle_info(:select_new_drawer, socket) do
    # Clear current drawer and select new one
    InMemoryDB.clear_drawer()

    # Show announcement for new round
    show_announcement(socket, "New Round!", "Selecting new drawer...")

    # Broadcast to start new round
    Phoenix.PubSub.broadcast(Drawlly.PubSub, @topic, {:new_round})

    # Clear canvas for all players
    Phoenix.PubSub.broadcast(Drawlly.PubSub, @topic, :clear_canvas)

    # Select new drawer after a delay
    Process.send_after(self(), :auto_select_drawer, 1000)

    {:noreply, socket}
  end

  def handle_info(:auto_select_drawer, socket) do
    # Auto-select new drawer
    case InMemoryDB.has_drawer?() do
      false ->
        drawer = InMemoryDB.try_set_random_drawer()

        if drawer do
          show_announcement(socket, "New Drawer!", "#{drawer.username} is now drawing!")
          Phoenix.PubSub.broadcast(Drawlly.PubSub, @topic, {:drawer_selected, drawer})
        end

      true ->
        # Already have a drawer
        drawer = InMemoryDB.get_current_drawer()
        Phoenix.PubSub.broadcast(Drawlly.PubSub, @topic, {:set_drawer, drawer})
    end

    {:noreply,
     socket |> assign(:round_over, false) |> assign(:guessed, false) |> assign(:word, nil)}
  end

  def handle_info({:new_round}, socket) do
    # Reset game state for new round
    {:noreply,
     socket
     |> assign(:guessed, false)
     |> assign(:word, nil)
     |> assign(:round_over, false)
     |> assign(:drawer_selecting_word, false)
     |> assign(:time_left, 60)
     |> assign(:list_messages, [])}
  end

  defp progress_percent(time_left, time_total) do
    Float.round(time_left / time_total * 100, 1)
  end

  @impl true
  def handle_info({:info_all}, socket) do
    {:noreply, socket |> assign(:list_user, InMemoryDB.all_players())}
  end

  def handle_info({:new_msg, %{msg: new_msg}}, socket) do
    # Update score
    if new_msg.content == socket.assigns.word do
      InMemoryDB.update_is_guess(new_msg.sender.id)
      InMemoryDB.update_score(new_msg.sender.id, 100)
    end

    # Broadcast correct guess
    is_others_guess = InMemoryDB.is_others_guess(socket.assigns.current_drawer.id)

    if is_others_guess do
      Phoenix.PubSub.broadcast(Drawlly.PubSub, @topic, {:correct_guess})
    end

    Phoenix.PubSub.broadcast(Drawlly.PubSub, @topic, {:info_all})

    # # Mark round as over
    # socket = socket |> assign(:guessed, true) |> assign(:round_over, true)

    # # Auto-select new drawer after delay
    # Process.send_after(self(), :select_new_drawer, 3000)

    #   {:noreply, socket}
    # else
    # Regular message
    updated_list_msg = [new_msg | socket.assigns.list_messages]
    {:noreply, socket |> assign(:list_messages, updated_list_msg)}
    # end
  end

  def handle_info({:correct_guess}, socket) do
    {
      :noreply,
      socket
      |> assign(:list_user, InMemoryDB.all_players())
      |> assign(:guessed, true)
      |> assign(:round_over, true)
      |> assign(:time_left, 0)
    }
  end

  def handle_info({:whiteboard_stroke, %{"stroke" => stroke, "client_id" => client_id}}, socket) do
    # Only process strokes when game is active
    if !socket.assigns.guessed && !socket.assigns.drawer_selecting_word do
      {:noreply,
       push_event(socket, "remote_stroke", %{"stroke" => stroke, "client_id" => client_id})}
    else
      {:noreply, socket}
    end
  end

  @impl true
  def handle_info(:clear_canvas, socket) do
    {:noreply, push_event(socket, "clear_canvas", %{})}
  end

  defp show_announcement(socket, title, message) do
    # Cancel any existing announcement timer
    if socket.assigns.announcement_timer_ref do
      Process.cancel_timer(socket.assigns.announcement_timer_ref)
    end

    # Set the announcement
    socket =
      socket
      |> assign(:show_announcement, true)
      |> assign(:announcement_title, title)
      |> assign(:announcement_message, message)

    # Schedule to hide the announcement after 3 seconds
    timer_ref = Process.send_after(self(), :hide_announcement, 3000)

    socket |> assign(:announcement_timer_ref, timer_ref)
  end

  def handle_info(:hide_announcement, socket) do
    {:noreply,
     socket
     |> assign(:show_announcement, false)
     |> assign(:announcement_timer_ref, nil)}
  end
end
