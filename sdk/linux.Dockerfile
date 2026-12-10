# The OO-2 SDK's Linux build (build-linux.sh), in the Python Packaging Authority's manylinux_2_28 image for the
# architecture (AlmaLinux 8): glibc 2.28, so that the tools run on any Linux from then on (Debian 10, Ubuntu 18.10,
# RHEL 8 and their successors), with a current GCC and CMake (ooe-6502 needs GCC 12 or later). build-linux.sh names
# the image by its digest. The build context is a staged folder (stage.sh); the result is the archive and its
# .sha256, and nothing else.
ARG BASE
FROM ${BASE} AS build
COPY . /stage
ARG PLATFORM
RUN sh /stage/sdk/make-sdk.sh /stage "${PLATFORM}" /out

FROM scratch
COPY --from=build /out/ /
