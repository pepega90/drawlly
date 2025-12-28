let Hooks = {};

Hooks.ChatForm = {
  mounted() {
    this.el.addEventListener("submit", (e) => {
      e.preventDefault();
      const input = document.getElementById("chat-input");
      const message = input.value.trim();

      if (message) {
        this.pushEvent("input-msg", { msg: message });
        input.value = "";
      }
    });
  },
};

Hooks.WhiteboardHook = {
  mounted() {
    this.canvas = this.el.querySelector("#whiteboard-canvas");
    this.ctx = this.canvas.getContext("2d");
    this.canvas.style.cursor = "crosshair";

    // Setup canvas
    this.setupCanvas();

    // Brush controls
    this.brushInput = document.getElementById("brush-size");
    this.colorInput = document.getElementById("brush-color");

    this.clientId = this.el.dataset.clientId || "client:unknown";

    // Drawing state
    this.drawing = false;
    this.currentStroke = {
      points: [],
      color: this.colorInput.value,
      size: parseInt(this.brushInput.value, 10),
    };
    this.lastSent = 0;

    // Event listeners
    this.setupEventListeners();

    // Handle server events
    this.handleEvent("remote_stroke", (payload) => {
      this.drawRemoteStroke(payload);
    });

    this.handleEvent("clear_canvas", () => {
      this.clearCanvas();
    });
  },

  setupCanvas() {
    const updateSize = () => {
      const rect = this.canvas.parentElement.getBoundingClientRect();
      const dpr = window.devicePixelRatio || 1;

      this.canvas.width = rect.width * dpr;
      this.canvas.height = rect.height * dpr;
      this.canvas.style.width = `${rect.width}px`;
      this.canvas.style.height = `${rect.height}px`;

      this.ctx.scale(dpr, dpr);
    };

    updateSize();
    window.addEventListener("resize", () => updateSize());
  },

  setupEventListeners() {
    // Mouse events
    this.canvas.addEventListener("mousedown", (e) => this.startStroke(e));
    this.canvas.addEventListener("mousemove", (e) => this.drawStroke(e));
    window.addEventListener("mouseup", () => this.endStroke());

    // Touch events
    this.canvas.addEventListener("touchstart", (e) => this.startStroke(e));
    this.canvas.addEventListener("touchmove", (e) => this.drawStroke(e));
    window.addEventListener("touchend", () => this.endStroke());
  },

  startStroke(e) {
    e.preventDefault();
    this.drawing = true;
    const point = this.getCoordinates(e);

    this.currentStroke = {
      points: [point],
      color: this.colorInput.value,
      size: parseInt(this.brushInput.value, 10),
    };

    this.drawPoint(point);
  },

  drawStroke(e) {
    if (!this.drawing) return;
    e.preventDefault();

    const point = this.getCoordinates(e);
    this.currentStroke.points.push(point);
    this.drawPoint(point);

    // Send batch every 5 points
    if (this.currentStroke.points.length % 5 === 0) {
      this.sendStroke();
    }
  },

  endStroke() {
    if (!this.drawing) return;
    this.drawing = false;

    if (this.currentStroke.points.length > 0) {
      this.sendStroke();
    }
  },

  getCoordinates(e) {
    const rect = this.canvas.getBoundingClientRect();
    let x, y;

    if (e.touches && e.touches.length > 0) {
      x = e.touches[0].clientX - rect.left;
      y = e.touches[0].clientY - rect.top;
    } else {
      x = e.clientX - rect.left;
      y = e.clientY - rect.top;
    }

    return { x, y };
  },

  drawPoint(point) {
    const { x, y } = point;
    const size = this.currentStroke.size;
    const color = this.currentStroke.color;

    this.ctx.fillStyle = color;
    this.ctx.beginPath();
    this.ctx.arc(x, y, size / 2, 0, Math.PI * 2);
    this.ctx.fill();
  },

  sendStroke() {
    if (this.currentStroke.points.length === 0) return;

    this.pushEvent("stroke", {
      stroke: this.currentStroke,
      client_id: this.clientId,
    });

    // Keep last point for continuity
    const lastPoint =
      this.currentStroke.points[this.currentStroke.points.length - 1];
    this.currentStroke.points = [lastPoint];
  },

  drawRemoteStroke(payload) {
    if (!payload || !payload.stroke || payload.client_id === this.clientId)
      return;

    const stroke = payload.stroke;
    if (!stroke.points || stroke.points.length < 2) return;

    this.ctx.lineCap = "round";
    this.ctx.lineJoin = "round";
    this.ctx.lineWidth = stroke.size || 3;
    this.ctx.strokeStyle = stroke.color || "#111827";

    this.ctx.beginPath();
    this.ctx.moveTo(stroke.points[0].x, stroke.points[0].y);

    for (let i = 1; i < stroke.points.length; i++) {
      this.ctx.lineTo(stroke.points[i].x, stroke.points[i].y);
    }

    this.ctx.stroke();
  },

  clearCanvas() {
    this.ctx.clearRect(0, 0, this.canvas.width, this.canvas.height);
  },

  destroyed() {
    window.removeEventListener("resize", this.updateCanvasSize);
  },
};

export default Hooks;
