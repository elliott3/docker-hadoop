FROM wxwmatt/hadoop-release:2.1.0-hadoop3.3.1-java8

ENV HADOOP_CLASSPATH=${JAVA_HOME}/lib/tools.jar
ADD entrypoint.sh /entrypoint.sh

# Fix Debian buster repositories (buster is archived -> 404)
RUN sed -i 's|http://deb.debian.org/debian|http://archive.debian.org/debian|g' /etc/apt/sources.list && \
    sed -i 's|http://security.debian.org/debian-security|http://archive.debian.org/debian-security|g' /etc/apt/sources.list && \
    sed -i '/buster-updates/d' /etc/apt/sources.list && \
    printf 'Acquire::Check-Valid-Until "false";\n' > /etc/apt/apt.conf.d/99no-check-valid-until

# Install Python 3 + pip, plus curl (useful for healthchecks)
RUN apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      python3 \
      python3-pip \
      curl && \
    ln -sf /usr/bin/python3 /usr/bin/python && \
    python3 --version && \
    pip3 --version && \
    rm -rf /var/lib/apt/lists/*

RUN chmod a+x /entrypoint.sh
ENTRYPOINT ["/entrypoint.sh"]