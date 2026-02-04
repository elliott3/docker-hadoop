FROM wxwmatt/hadoop-base:2.1.1-hadoop3.3.1-java8

# --- Fix Debian buster repositories (buster is archived -> 404) ---
RUN sed -i 's|http://deb.debian.org/debian|http://archive.debian.org/debian|g' /etc/apt/sources.list && \
    sed -i 's|http://security.debian.org/debian-security|http://archive.debian.org/debian-security|g' /etc/apt/sources.list && \
    sed -i '/buster-updates/d' /etc/apt/sources.list && \
    printf 'Acquire::Check-Valid-Until "false";\n' > /etc/apt/apt.conf.d/99no-check-valid-until

# --- OS packages (include curl for HEALTHCHECK) ---
# Ensure pip tooling exists (Debian packaging is more reliable here)
RUN apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      python3 \
      python3-pip \
      python3-setuptools \
      python3-wheel && \
    ln -sf /usr/bin/python3 /usr/bin/python && \
    rm -rf /var/lib/apt/lists/*

# Upgrade pip itself (helps with modern packages)
RUN python3 -m pip install --no-cache-dir --upgrade pip

# Install core build helpers first
RUN python3 -m pip install --no-cache-dir setuptools wheel

# Then install the rest (order matters)
RUN python3 -m pip install --no-cache-dir py4j numpy pandas matplotlib notebook

# Finally pyspark (big, slower)
RUN python3 -m pip install --no-cache-dir pyspark==3.4.4

# --- Python packages ---
RUN pip3 install --no-cache-dir \
      wheel \
      setuptools \
      py4j \
      pyspark \
      numpy \
      pandas \
      notebook \
      matplotlib

HEALTHCHECK CMD curl -f http://localhost:9870/ || exit 1

ENV HDFS_CONF_dfs_namenode_name_dir=file:///hadoop/dfs/name
RUN mkdir -p /hadoop/dfs/name
VOLUME /hadoop/dfs/name

ADD run.sh /run.sh
RUN chmod a+x /run.sh

EXPOSE 9870

CMD ["/run.sh"]