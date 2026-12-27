FROM debian:bookworm

ARG age_VERSION
ARG BUILD_VERSION
ARG FULL_VERSION
ARG ARCH
ARG AGE_RELEASE

RUN mkdir -p /output/usr/bin \
    /output/usr/share/doc/age \
    /output/usr/share/man/man1 \
    /output/DEBIAN

COPY ${AGE_RELEASE}/age ${AGE_RELEASE}/age-keygen ${AGE_RELEASE}/age-inspect /output/usr/bin/
COPY ${AGE_RELEASE}/age-plugin-batchpass ${AGE_RELEASE}/age-plugin-pq /output/usr/bin/
COPY ${AGE_RELEASE}/age-plugin-tag ${AGE_RELEASE}/age-plugin-tagpq /output/usr/bin/
COPY ${AGE_RELEASE}/man/ /output/usr/share/man/man1/
COPY output/DEBIAN/control /output/DEBIAN/
COPY output/DEBIAN/postinst /output/DEBIAN/postinst
COPY output/copyright /output/usr/share/doc/age/
COPY output/changelog.Debian /output/usr/share/doc/age/
COPY output/README.md /output/usr/share/doc/age/

RUN gzip -9n /output/usr/share/man/man1/*.1
RUN sed -i "s/FULL_VERSION/${FULL_VERSION%_*}/" /output/usr/share/doc/age/changelog.Debian \
 && gzip -9n /output/usr/share/doc/age/changelog.Debian
RUN sed -i "s/age_VERSION/$age_VERSION/" /output/DEBIAN/control \
 && sed -i "s/BUILD_VERSION/$BUILD_VERSION/" /output/DEBIAN/control \
 && sed -i "s/SUPPORTED_ARCHITECTURES/$ARCH/" /output/DEBIAN/control

# Host umask leaks through COPY (trap 33): normalise the modes.
RUN chmod 755 /output/usr/bin/* /output/DEBIAN/postinst \
 && find /output/usr/share -type f -exec chmod 644 {} + \
 && find /output -type d -exec chmod 755 {} + \
 && chmod 644 /output/DEBIAN/control

RUN dpkg-deb --root-owner-group -Zxz --build /output /age_${FULL_VERSION}.deb
