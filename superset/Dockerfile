FROM apache/superset:latest

# Switch to root to install OS-level dependencies
USER root

# Install MySQL client dependencies required for building the mysqlclient Python package
RUN apt-get update -y && \
    apt-get install -y default-libmysqlclient-dev pkg-config gcc && \
    rm -rf /var/lib/apt/lists/*

# Install the high-performance mysqlclient Python driver into the virtual environment
RUN pip install --target /app/.venv/lib/python3.10/site-packages mysqlclient

# Switch back to the superset user
USER superset
