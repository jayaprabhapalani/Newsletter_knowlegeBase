.PHONY: start stop reset logs build ingest search ask worker-logs flower

# ── Bring everything up ──────────────────────────────────────────────────────
start:
	docker compose up -d
	@echo "\n✅  Services:"
	@echo "   API      → http://localhost:8000/docs"
	@echo "   Flower   → http://localhost:5555  (Celery tasks)"
	@echo "   Adminer  → http://localhost:8081  (Postgres browser)"
	@echo "   Embedder → http://localhost:8001/health\n"

# ── Stop (keeps data volumes) ────────────────────────────────────────────────
stop:
	docker compose down

# ── Nuke everything including data ──────────────────────────────────────────
reset:
	docker compose down -v

# ── Rebuild images after code changes ───────────────────────────────────────
build:
	docker compose build

# ── Stream all logs ──────────────────────────────────────────────────────────
logs:
	docker compose logs -f

# ── Worker logs only ─────────────────────────────────────────────────────────
worker-logs:
	docker compose logs -f worker

# ── Open Flower in browser ───────────────────────────────────────────────────
flower:
	open http://localhost:5555 || xdg-open http://localhost:5555

# ── Ingest The Neural Maze ───────────────────────────────────────────────────
ingest:
	curl -s -X POST http://localhost:8000/publications \
	  -H "Content-Type: application/json" \
	  -d '{"feed_url": "https://theneuralmaze.com/feed"}' | python3 -m json.tool

# ── BM25 search ──────────────────────────────────────────────────────────────
search:
	curl -s "http://localhost:8000/search?q=agents&mode=sparse" | python3 -m json.tool

# ── Hybrid search ────────────────────────────────────────────────────────────
search-hybrid:
	curl -s "http://localhost:8000/search?q=agents&mode=hybrid" | python3 -m json.tool

# ── Ask a question ───────────────────────────────────────────────────────────
ask:
	curl -s -X POST http://localhost:8000/ask \
	  -H "Content-Type: application/json" \
	  -d '{"question": "How do durable execution engines handle failure recovery?"}' \
	  | python3 -m json.tool

# ── Health check ─────────────────────────────────────────────────────────────
health:
	curl -s http://localhost:8000/health | python3 -m json.tool