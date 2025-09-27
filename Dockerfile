# Use an official Python runtime as a parent image
FROM python:3.12-slim-bookworm

# Install curl and certificates (required for uv installer)
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl ca-certificates \
 && rm -rf /var/lib/apt/lists/*

# Download the latest uv installer
ADD https://astral.sh/uv/install.sh /uv-installer.sh

# Run the installer then remove it
RUN sh /uv-installer.sh && rm /uv-installer.sh

# Ensure uv binary is on the PATH
ENV PATH="/root/.local/bin/:$PATH"

# Set the working directory inside the container
WORKDIR /code

# Copy dependency files first (for build caching)
COPY pyproject.toml uv.lock /code/

# Install dependencies
RUN uv sync --frozen

# Copy your application code
COPY ./app /code/app

# Expose container port 80
EXPOSE 80

# Run FastAPI app on port 80
CMD ["uv", "run", "fastapi", "run", "app/main.py", "--port", "80"]
