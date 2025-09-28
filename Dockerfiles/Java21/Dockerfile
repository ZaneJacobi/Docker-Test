FROM alpine

RUN apk update
RUN apk upgrade
RUN apk add openjdk21

WORKDIR /home/app
ARG MAIN_NAME

ENTRYPOINT ["/bin/sh", "-c"]
CMD ["if [ \"$PHASE\" = \"Build\" ]; then chmod +x Build.sh && ./Build.sh; else chmod +x Run.sh && ./Run.sh; fi"]