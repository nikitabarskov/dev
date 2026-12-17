FROM public.ecr.aws/spacelift/runner-terraform:latest@sha256:a80bdc58574496b4c7dc4ea2ce8546c95bdccbf3e925053a0ae0f533c8347961 AS spacelift
FROM docker.io/1password/op:2@sha256:8e751969bdf5aa4e809486b1c49f5aff7ef342e0e4eabe7abbfc233c22543524 AS op

FROM spacelift AS main

COPY --from=op /usr/local/bin/op /usr/local/bin/op

# The 1Password provider v3 is linked against glibc; the base image uses musl.
# https://github.com/1Password/terraform-provider-onepassword/issues/340
USER root
# hadolint ignore=DL3018
RUN apk add --no-cache gcompat

WORKDIR /tmp

USER spacelift
