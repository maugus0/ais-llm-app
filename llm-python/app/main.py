import httpx
from fastapi import FastAPI
from fastapi.responses import JSONResponse

from app.config import settings
from app.controller.ai_controller import router as ai_router

app = FastAPI(
    title="Spring AI with Ollama - Text Analysis API",
    version="1.0.0",
    description=(
        "RESTful APIs for AI-powered text analysis including classification, "
        "sentiment analysis, summarization, and intent detection using Ollama with Llama models."
    ),
    docs_url="/swagger-ui.html",
    openapi_url="/api-docs",
    contact={
        "name": "AI API Support",
        "email": "support@example.com",
    },
    servers=[
        {"url": f"http://localhost:{settings.SERVER_PORT}", "description": "Local Development Server"}
    ],
)

app.include_router(ai_router)


@app.exception_handler(httpx.HTTPStatusError)
async def ollama_http_error(request, exc: httpx.HTTPStatusError):
    """Return a clear message when Ollama is unreachable or returns an error."""
    if exc.request.url.host in ("localhost", "127.0.0.1") and "11434" in str(exc.request.url):
        return JSONResponse(
            status_code=503,
            content={
                "error": "Ollama is not available. Install Ollama, start it, and pull a model (e.g. ollama pull gemma:2b).",
                "detail": str(exc),
            },
        )
    return JSONResponse(status_code=502, content={"error": str(exc)})


if __name__ == "__main__":
    import uvicorn

    uvicorn.run("app.main:app", host="0.0.0.0", port=settings.SERVER_PORT, reload=True)
