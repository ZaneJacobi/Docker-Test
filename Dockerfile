FROM ruby:3.4.5

RUN mkdir /app
WORKDIR /app
COPY . /app