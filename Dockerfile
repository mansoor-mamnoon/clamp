# The proved program and nothing else. CI puts it in out/.
FROM scratch
COPY out/clamp /clamp
WORKDIR /work
ENTRYPOINT ["/clamp"]
