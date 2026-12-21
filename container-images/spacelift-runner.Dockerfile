FROM public.ecr.aws/spacelift/runner-terraform:latest@sha256:a80bdc58574496b4c7dc4ea2ce8546c95bdccbf3e925053a0ae0f533c8347961 AS spacelift
FROM docker.io/1password/op:2@sha256:c10e5bcacebcfe076103a1346db6844b40951ddefb6c9c74b0f54ef7c0892a53 AS op

FROM spacelift AS main

COPY --from=op /usr/local/bin/op /usr/local/bin/op

# The 1Password provider v3 is linked against glibc; the base image uses musl.
# https://github.com/1Password/terraform-provider-onepassword/issues/340
USER root
# hadolint ignore=DL3018
RUN apk add --no-cache gcompat

WORKDIR /tmp

USER spacelift
