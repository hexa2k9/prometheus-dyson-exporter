FROM cgr.dev/chainguard/wolfi-base:latest AS builder

ADD . /work
WORKDIR /work

RUN set -eux \
  && apk add --no-cache python-3.14 py3.14-pip py3.14-virtualenv build-base \
  && python3.14 -m virtualenv /opt/virtualenv \
  && /opt/virtualenv/bin/pip install .

FROM cgr.dev/chainguard/wolfi-base:latest

ENV PYTHONUNBUFFERED=1
ENV PYTHONDONTWRITEBYTECODE=1

# Set Environment Variables
ENV EXPORTER_PORT="9672"
ENV EXPORTER_LOG_LEVEL="INFO"
ENV CONFIG_PATH="/config/devices.ini"
ENV DYSON_SERIAL=""
ENV DYSON_CREDENTIAL=""
ENV DYSON_DEVICE_TYPE=""
ENV DYSON_IP=""

RUN set -eux \
    && apk add --no-cache python-3.14

COPY --from=builder /opt/virtualenv /opt/virtualenv

EXPOSE 9672

ENTRYPOINT [ "/opt/virtualenv/bin/python", "/opt/virtualenv/bin/dyson-exporter" ]
