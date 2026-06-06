import com.sun.net.httpserver.HttpServer;
import com.sun.net.httpserver.HttpHandler;
import com.sun.net.httpserver.HttpExchange;
import java.io.IOException;
import java.net.*;
import java.net.http.*;
import java.net.http.HttpRequest.BodyPublishers;
import java.net.http.HttpResponse.BodyHandlers;
import java.nio.charset.StandardCharsets;
import java.time.Duration;

/**
 * ARVoice Java API — REST proxy para YOLO y Flowise
 * Puerto: 8080
 *
 * Endpoints:
 *   GET  /health               → estado del servidor
 *   GET  /detect/frame         → delega a YOLO (modo imagen: respuesta informativa)
 *   POST /detect               → sube imagen a YOLO y retorna detecciones
 *   POST /chat                 → delega a Flowise
 *   POST /keyboard-detected    → recibe notificación de YOLO y avisa a Flowise
 */
public class ARVoiceAPI {

    static final String YOLO_BASE   = System.getenv().getOrDefault("YOLO_API",   "http://yolo:8001");
    static final String FLOWISE_URL = System.getenv().getOrDefault("FLOWISE_URL",
        "http://flowise:3000/api/v1/prediction/c600bdeb-775f-460c-8579-ed3ce436dcac");

    static final HttpClient HTTP = HttpClient.newBuilder()
        .connectTimeout(Duration.ofSeconds(10))
        .build();

    public static void main(String[] args) throws Exception {
        int port = Integer.parseInt(System.getenv().getOrDefault("SERVER_PORT", "8080"));
        HttpServer server = HttpServer.create(new InetSocketAddress(port), 0);

        server.createContext("/health",            new HealthHandler());
        server.createContext("/detect/frame",      new DetectFrameHandler());
        server.createContext("/chat",              new ChatHandler());
        server.createContext("/keyboard-detected", new KeyboardDetectedHandler());

        server.setExecutor(java.util.concurrent.Executors.newFixedThreadPool(10));
        server.start();
        System.out.println("ARVoice Java API corriendo en puerto " + port);
        System.out.println("YOLO_API   = " + YOLO_BASE);
        System.out.println("FLOWISE    = " + FLOWISE_URL);
    }

    // ── CORS + helpers ───────────────────────────────────────────────────────

    static void addCors(HttpExchange ex) {
        ex.getResponseHeaders().add("Access-Control-Allow-Origin",  "*");
        ex.getResponseHeaders().add("Access-Control-Allow-Methods", "GET, POST, OPTIONS");
        ex.getResponseHeaders().add("Access-Control-Allow-Headers", "Content-Type");
    }

    static void sendJson(HttpExchange ex, int code, String json) throws IOException {
        addCors(ex);
        byte[] bytes = json.getBytes(StandardCharsets.UTF_8);
        ex.getResponseHeaders().add("Content-Type", "application/json; charset=utf-8");
        ex.sendResponseHeaders(code, bytes.length);
        ex.getResponseBody().write(bytes);
        ex.getResponseBody().close();
    }

    static void handleOptions(HttpExchange ex) throws IOException {
        addCors(ex);
        ex.sendResponseHeaders(204, -1);
        ex.getResponseBody().close();
    }

    // ── /health ──────────────────────────────────────────────────────────────

    static class HealthHandler implements HttpHandler {
        public void handle(HttpExchange ex) throws IOException {
            if (ex.getRequestMethod().equalsIgnoreCase("OPTIONS")) { handleOptions(ex); return; }
            sendJson(ex, 200,
                "{\"status\":\"ok\","
                + "\"service\":\"arvoice-java-api\","
                + "\"yolo\":\""    + YOLO_BASE   + "\","
                + "\"flowise\":\"" + FLOWISE_URL + "\"}");
        }
    }

    // ── /detect/frame ────────────────────────────────────────────────────────
    // Cámara desactivada: informa que se debe usar POST /detect con imagen

    static class DetectFrameHandler implements HttpHandler {
        public void handle(HttpExchange ex) throws IOException {
            if (ex.getRequestMethod().equalsIgnoreCase("OPTIONS")) { handleOptions(ex); return; }
            sendJson(ex, 200,
                "{\"error\":\"camera_disabled\","
                + "\"message\":\"Envía una imagen vía POST /detect\","
                + "\"keyboard_detected\":false,"
                + "\"total\":0,"
                + "\"detections\":[]}");
        }
    }

    // ── /chat → Flowise ──────────────────────────────────────────────────────

    static class ChatHandler implements HttpHandler {
        public void handle(HttpExchange ex) throws IOException {
            if (ex.getRequestMethod().equalsIgnoreCase("OPTIONS")) { handleOptions(ex); return; }
            try {
                String body = new String(ex.getRequestBody().readAllBytes(), StandardCharsets.UTF_8);

                // Acepta {"prompt":"X"} o {"question":"X"}
                String question = body.contains("\"prompt\"")
                    ? body.replace("\"prompt\"", "\"question\"")
                    : body;

                HttpRequest req = HttpRequest.newBuilder()
                    .uri(URI.create(FLOWISE_URL))
                    .header("Content-Type", "application/json")
                    .POST(BodyPublishers.ofString(question, StandardCharsets.UTF_8))
                    .timeout(Duration.ofSeconds(120))
                    .build();

                HttpResponse<String> resp = HTTP.send(req, BodyHandlers.ofString());
                sendJson(ex, resp.statusCode(), resp.body());

            } catch (Exception e) {
                System.err.println("[Java] Error en /chat: " + e.getMessage());
                sendJson(ex, 502, "{\"error\":\"" + e.getMessage() + "\"}");
            }
        }
    }

    // ── /keyboard-detected → Flowise ─────────────────────────────────────────
    // YOLO llama a este endpoint cuando detecta un teclado en una imagen.
    // Java lo recibe y avisa a Flowise con un mensaje estructurado.

    static class KeyboardDetectedHandler implements HttpHandler {
        public void handle(HttpExchange ex) throws IOException {
            if (ex.getRequestMethod().equalsIgnoreCase("OPTIONS")) { handleOptions(ex); return; }
            try {
                String body = new String(ex.getRequestBody().readAllBytes(), StandardCharsets.UTF_8);

                // Construir pregunta para Flowise
                String escaped    = body.replace("\\", "\\\\").replace("\"", "\\\"");
                String flowiseMsg = "{\"question\":\"Esto es un teclado. Detecciones YOLO: " + escaped + "\"}";

                HttpRequest req = HttpRequest.newBuilder()
                    .uri(URI.create(FLOWISE_URL))
                    .header("Content-Type", "application/json")
                    .POST(BodyPublishers.ofString(flowiseMsg, StandardCharsets.UTF_8))
                    .timeout(Duration.ofSeconds(120))
                    .build();

                HttpResponse<String> resp = HTTP.send(req, BodyHandlers.ofString());
                System.out.println("[Java] Teclado detectado → Flowise respondió " + resp.statusCode());

                sendJson(ex, 200,
                    "{\"status\":\"notified\","
                    + "\"flowise_status\":" + resp.statusCode() + ","
                    + "\"flowise\":" + resp.body() + "}");

            } catch (Exception e) {
                System.err.println("[Java] Error en /keyboard-detected: " + e.getMessage());
                sendJson(ex, 502, "{\"error\":\"" + e.getMessage() + "\"}");
            }
        }
    }
}
