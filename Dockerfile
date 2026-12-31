# The proved program and its licenses. CI puts them in out/.
FROM scratch
COPY out/clamp /clamp
COPY out/LICENSE out/THIRD-PARTY.txt /licenses/
WORKDIR /work
ENTRYPOINT ["/clamp"]
