
export default {
  async fetch(request, env) {
    const url = new URL(request.url);

    const corsHeaders = {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
      "Access-Control-Allow-Headers": "Content-Type, Authorization"
    };

    if (request.method === "OPTIONS") {
      return new Response(null, { headers: corsHeaders });
    }

    const respond = (data, status = 200) =>
      new Response(JSON.stringify(data), {
        status,
        headers: {
          ...corsHeaders,
          "Content-Type": "application/json"
        }
      });

    if (url.pathname === "/api/health") {
      return respond({
        success: true,
        app: "DRIPS PAY",
        backend: "online",
        database: env.DB ? "connected" : "not connected"
      });
    }

    if (url.pathname === "/api/db-test") {
      if (!env.DB) {
        return respond({
          success: false,
          message: "D1 database binding is missing"
        }, 503);
      }

      try {
        const result = await env.DB
          .prepare("SELECT 1 AS database_test")
          .first();

        return respond({
          success: true,
          database: "connected",
          result
        });
      } catch (error) {
        return respond({
          success: false,
          message: "Database test failed"
        }, 500);
      }
    }

    return respond({
      success: true,
      app: "DRIPS PAY API",
      message: "Backend is running"
    });
  }
};
