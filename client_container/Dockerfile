FROM alpine:3.20

RUN apk add --no-cache bash openssh-client rsync sshpass mc

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
COPY hpc-sync /usr/local/bin/hpc-sync
COPY hpc-submit /usr/local/bin/hpc-submit
COPY hpc-pull /usr/local/bin/hpc-pull
COPY hpc-status /usr/local/bin/hpc-status
COPY hpc-cancel /usr/local/bin/hpc-cancel

RUN chmod +x /usr/local/bin/entrypoint.sh \
    /usr/local/bin/hpc-sync \
    /usr/local/bin/hpc-submit \
    /usr/local/bin/hpc-pull \
    /usr/local/bin/hpc-status \
    /usr/local/bin/hpc-cancel

WORKDIR /workspace
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["/bin/bash"]

