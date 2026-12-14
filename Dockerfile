FROM gilleslamiral/imapsync:latest
LABEL maintainer="BoD <BoD@JRAF.org>"

USER root
RUN wget -q -O /usr/local/bin/supercronic https://github.com/aptible/supercronic/releases/download/v0.2.52/supercronic-linux-amd64 \
    && echo 'e618162b8c48b42027460defcfebf68349011c99c65e263a9965623a035be48f  /usr/local/bin/supercronic' | sha256sum -c - \
    && chmod 0755 /usr/local/bin/supercronic

COPY sync-mail.sh /usr/local/bin/sync-mail
COPY sync-mail.crontab /etc/sync-mail.crontab

USER nobody:nogroup
RUN supercronic -test /etc/sync-mail.crontab

STOPSIGNAL SIGTERM
ENTRYPOINT ["/usr/local/bin/supercronic"]
CMD ["/etc/sync-mail.crontab"]
