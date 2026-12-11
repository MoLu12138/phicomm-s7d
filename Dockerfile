# syntax=docker/dockerfile:1
FROM --platform=$BUILDPLATFORM golang:1.27.5-alpine3.25 AS build

ARG TARGETOS
ARG TARGETARCH

WORKDIR /src
COPY phicomm-s7d.go favicon.svg ./
RUN CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} go build \
    -trimpath -ldflags="-s -w -buildid=" \
    -o /out/phicomm-s7d phicomm-s7d.go \
    && mkdir -p /out/data \
    && chown 10001:10001 /out/data

FROM scratch
COPY --from=build --chown=10001:10001 /out/phicomm-s7d /usr/local/bin/phicomm-s7d
COPY --chown=10001:10001 docker/config.example.json /etc/phicom-s7/config.json
COPY --from=build --chown=10001:10001 /out/data /data

USER 10001:10001
VOLUME ["/data"]
EXPOSE 30101/tcp
EXPOSE 8088/tcp
ENTRYPOINT ["/usr/local/bin/phicomm-s7d", "--config", "/etc/phicom-s7/config.json"]
