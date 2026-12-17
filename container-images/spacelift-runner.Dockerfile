FROM public.ecr.aws/spacelift/runner-terraform:latest@sha256:69221b41f8702c0935b276c63d96b5da4c12af8a5de69c433e152931509d09d2 AS spacelift
FROM docker.io/1password/op:2@sha256:08503f72b054f2673537d42b5f016e377c351a0f07336f7d7519ba5234c697c3 AS op

FROM spacelift AS main

COPY --from=op /usr/local/bin/op /usr/local/bin/op

WORKDIR /tmp

USER spacelift
