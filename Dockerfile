# syntax=docker/dockerfile:1

ARG RUBY_VERSION=3.3.6
FROM ruby:$RUBY_VERSION-slim

# 作業ディレクトリ
WORKDIR /rails

# 基本パッケージ
RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y \
      build-essential \
      git \
      libpq-dev \
      libyaml-dev \
      nodejs \
      npm \
      curl \
      libvips \
      postgresql-client \
      && rm -rf /var/lib/apt/lists/*

# Yarn インストール
RUN npm install -g yarn

# Gemfile をコピーしてインストール
COPY Gemfile Gemfile.lock ./
RUN gem install bundler && bundle install

# Node modules
COPY package.json yarn.lock ./
RUN yarn install --immutable

# アプリケーションコードをコピー
COPY . .

# 非 root ユーザ作成
RUN groupadd --system --gid 1000 rails && \
    useradd rails --uid 1000 --gid 1000 --create-home --shell /bin/bash
USER 1000:1000

WORKDIR /rails

# Rails サーバーを直接起動（開発用）
EXPOSE 3000
CMD ["rails", "server", "-b", "0.0.0.0", "-p", "3000"]
