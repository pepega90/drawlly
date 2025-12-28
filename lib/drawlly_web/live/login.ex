defmodule DrawllyWeb.Live.Login do
  use DrawllyWeb, :live_view
  alias Drawlly.InMemoryDB

  @impl true
  def render(assigns) do
    ~H"""
    <div class="min-h-screen flex items-center justify-center p-4">
      <div class="w-full max-w-md relative">
        <!-- Floating Emojis Decoration -->
        <div class="absolute top-1/4 left-10 emoji-float" style="animation-delay: 0s;">
          <span class="text-4xl">🎨</span>
        </div>
        
        <div class="absolute top-1/3 right-10 emoji-float" style="animation-delay: 1s;">
          <span class="text-4xl">✏️</span>
        </div>
        
        <div class="absolute bottom-1/3 left-20 emoji-float" style="animation-delay: 2s;">
          <span class="text-4xl">🖌️</span>
        </div>
        
        <div class="absolute bottom-1/4 right-20 emoji-float" style="animation-delay: 3s;">
          <span class="text-4xl">🎯</span>
        </div>
        <!-- Main Card -->
        <div
          class="card rounded-3xl p-8"
          style="background: rgba(255, 255, 255, 0.95); backdrop-filter: blur(10px); box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);"
        >
          <!-- Logo/Header -->
          <div class="text-center mb-10">
            <div class="inline-block p-4 bg-gradient-to-r from-blue-500 to-purple-600 rounded-2xl mb-6">
              <i class="fas fa-paint-brush text-5xl text-white"></i>
            </div>
            
            <h1 class="text-4xl font-bold bg-gradient-to-r from-blue-600 to-purple-600 bg-clip-text text-transparent mb-2">
              Gartic.io Clone
            </h1>
            
            <p class="text-gray-600">Join the fun drawing and guessing game!</p>
          </div>
          <!-- Username Form -->
          <div class="mb-8">
            <form phx-submit="join_game" id="usernameForm">
              <div class="mb-6">
                <label for="username" class="block text-gray-700 font-medium mb-3 text-lg">
                  <i class="fas fa-user mr-2 text-blue-500"></i>Choose Your Username
                </label>
                <div class="relative">
                  <input
                    type="text"
                    id="username"
                    name="username"
                    placeholder="Enter a cool nickname..."
                    class="w-full px-6 py-4 text-lg rounded-2xl border-2 border-gray-200 focus:border-blue-500 focus:outline-none transition-all duration-300"
                    style="box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.2);"
                    autocomplete="off"
                    maxlength="20"
                    required
                  />
                  <div class="absolute right-4 top-1/2 transform -translate-y-1/2">
                    <i class="fas fa-edit text-gray-400"></i>
                  </div>
                </div>
                
                <div class="mt-3 text-sm text-gray-500 flex justify-between">
                  <span id="charCount" class="text-gray-400">0/20 characters</span>
                  <span>Keep it fun and friendly!</span>
                </div>
              </div>
              <!-- Join Button -->
              <button
                type="submit"
                id="joinButton"
                class="w-full py-4 bg-gradient-to-r from-blue-500 to-purple-600 text-white font-bold text-xl rounded-2xl hover:from-blue-600 hover:to-purple-700 transition-all duration-300"
                style="animation: pulse 2s infinite;"
              >
                <i class="fas fa-gamepad mr-3"></i>Join the Game!
              </button>
            </form>
          </div>
          <!-- Game Info -->
          <!-- Footer -->
          <div class="text-center text-gray-500 text-sm">
            <p>
              Already <span id="playerCount" class="font-bold text-blue-600">0</span> players online
            </p>
            
            <p class="mt-1">Let's create something amazing together! 🎨</p>
          </div>
        </div>
      </div>
    </div>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    # Get online players count (you'll need to implement this)
    player_count = 0

    {:ok,
     assign(socket,
       player_count: player_count,
       selected_avatar: "👤"
     )}
  end

  @impl true
  def handle_event("select_avatar", %{"avatar" => avatar}, socket) do
    {:noreply, assign(socket, selected_avatar: avatar)}
  end

  @impl true
  def handle_event("join_game", %{"username" => username}, socket) do
    # create a client id to let clients ignore their own remote echoes
    client_id = "client:" <> Integer.to_string(System.unique_integer([:positive]))
    created_user = InMemoryDB.insert_user(client_id, username)

    {:noreply,
     socket
     |> put_flash(:info, "Welcome #{username}!")
     |> push_navigate(to: ~p"/game/#{client_id}")}
  end

  @impl true
  def handle_event("update_char_count", %{"value" => value}, socket) do
    # You could update something here if needed
    {:noreply, socket}
  end
end
