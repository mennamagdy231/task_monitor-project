FROM ubuntu:22.04

RUN apt update && apt install -y jq curl bc

WORKDIR /app

COPY docker/collector/run.sh /app/run.sh

RUN chmod +x /app/run.sh

CMD ["/app/run.sh"]
