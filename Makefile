DOCKER ?= docker
IMAGE ?= conao3/imagick
TAG ?= latest

.PHONY: build smoke test push

build: Dockerfile
	$(DOCKER) build --tag "$(IMAGE):$(TAG)" .

smoke:
	DOCKER="$(DOCKER)" sh tests/smoke.sh "$(IMAGE):$(TAG)"

test: build
	$(MAKE) smoke

push: build
	$(DOCKER) push "$(IMAGE):$(TAG)"
