# Container image for MCP directories that start the server themselves
# (Glama builds this file, then sends initialize and tools/list over
# stdin/stdout). The entrypoint is the stdio server, the console script
# pyproject.toml declares. Not part of the wheel or the sdist.
FROM python:3.12-slim
WORKDIR /app
# Copy only what `pip install .` reads: the build metadata, the readme and
# licence it names, and the two packages. Nothing else in the build context
# (an untracked token file, a .venv, a local dist/) can reach an image layer,
# whatever .dockerignore lists.
COPY pyproject.toml README.md LICENSE ./
COPY oxford_ledge_mcp ./oxford_ledge_mcp
COPY oxford_ledge_mcp_core ./oxford_ledge_mcp_core
# The base install has no third-party dependencies (the built-in
# JSON-RPC-over-stdio loop). Use ".[mcp]" for the reference library.
RUN pip install --no-cache-dir .
# API mode: the hosted data, no key needed for tools/list or the 27 tools
# that answer without an Oxford Ledge account. Set OXFORD_LEDGE_API_KEY at
# run time for the two Researcher-tier tools, FRED_API_KEY for the FRED tools.
ENV OXFORD_LEDGE_URL=https://www.oxfordledge.com
ENTRYPOINT ["oxford-ledge-mcp"]
