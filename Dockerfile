FROM ruby:3.4.5-slim-bookworm

WORKDIR /app

COPY ./ ./

RUN apt-get update \
  && apt-get upgrade -y \
  && apt-get install -y \
    build-essential \
    pkg-config \
    imagemagick \
    libmagickwand-dev \
  && apt-get clean \
  && rm -rf /var/lib/apt/lists/*

RUN bundle install

ENV LANG=ja_JP.UTF-8


CMD [ "bash" ]