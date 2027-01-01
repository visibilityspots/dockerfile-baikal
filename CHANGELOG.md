## [v0.13.1-4] - 2027-01-01
### :bug: Bug Fixes
- [`3e203ab`](https://github.com/visibilityspots/dockerfile-baikal/commit/3e203abdcf32f68a2a64d770089f2de5e2cf3813) - **deps**: update the vendored twig to 3.32.1 *(commit by [@visibilityspots](https://github.com/visibilityspots))*

### :construction_worker: Build System
- [`83a7893`](https://github.com/visibilityspots/dockerfile-baikal/commit/83a78930acf8d45739a0d769866f199ccbf26de0) - **upstream-watch**: pass the Gotify token for bump-PR messages *(commit by [@visibilityspots](https://github.com/visibilityspots))*


## [v0.13.1-3] - 2026-12-19
### :bug: Bug Fixes
- [`c1f3357`](https://github.com/visibilityspots/dockerfile-baikal/commit/c1f3357cab326b33c85e7664c9cd75152ff3364e) - unbreak the build by claiming uid 101 before nginx is installed *(commit by [@visibilityspots](https://github.com/visibilityspots))*
- [`c81dc4b`](https://github.com/visibilityspots/dockerfile-baikal/commit/c81dc4b162ba39e8c48adf2e217a9a3e0d7b01f0) - **docker**: pin the nginx group to gid 101 *(commit by [@visibilityspots](https://github.com/visibilityspots))*
- [`98aca67`](https://github.com/visibilityspots/dockerfile-baikal/commit/98aca67b70c2997c1eb79d0eb4f29efa38373ec7) - do not pin gid 101 for the nginx group *(commit by [@visibilityspots](https://github.com/visibilityspots))*
- [`648d813`](https://github.com/visibilityspots/dockerfile-baikal/commit/648d813df026d32ce16b319d0ce9f94af3f1ead9) - create baikal before apk upgrade so it keeps uid and gid 101 *(commit by [@visibilityspots](https://github.com/visibilityspots))*

### :white_check_mark: Tests
- [`c74362d`](https://github.com/visibilityspots/dockerfile-baikal/commit/c74362d36c87998af20f41f78d67c4870cec8345) - check the uid of baikal, not its gid *(commit by [@visibilityspots](https://github.com/visibilityspots))*

### :construction_worker: Build System
- [`a9ce207`](https://github.com/visibilityspots/dockerfile-baikal/commit/a9ce20729c7e9f02db8f69e23d832037d1a6461c) - let upstream-tag read the version from the bump script *(commit by [@visibilityspots](https://github.com/visibilityspots))*
- [`0f6bf50`](https://github.com/visibilityspots/dockerfile-baikal/commit/0f6bf50230c9318dfedc8cccd2454ce97f4a7cd7) - **upstream-watch**: start on Argus' new-version event, no schedule *(commit by [@visibilityspots](https://github.com/visibilityspots))*
- [`ed88e8d`](https://github.com/visibilityspots/dockerfile-baikal/commit/ed88e8d35a3b691cb58d38b0234e6f22f3fccf2f) - pass the version Argus saw to upstream-watch *(commit by [@visibilityspots](https://github.com/visibilityspots))*


## [v0.13.1-2] - 2026-12-10
### :construction_worker: Build System
- [`d5a0ed7`](https://github.com/visibilityspots/dockerfile-baikal/commit/d5a0ed747d09212675dc3c3583488b632c33f64e) - open a tested PR for each new Baikal release *(commit by [@visibilityspots](https://github.com/visibilityspots))*


## [v0.13.1-1] - 2026-12-09
### :construction_worker: Build System
- [`8c6829e`](https://github.com/visibilityspots/dockerfile-baikal/commit/8c6829eef6f40247accabd5156bc0961b55fc772) - **deps**: bump baikal to 0.13.1 and alpine to 3.25 *(commit by [@visibilityspots](https://github.com/visibilityspots))*


## [v0.13.0-3] - 2026-11-17
### :construction_worker: Build System
- [`10bb988`](https://github.com/visibilityspots/dockerfile-baikal/commit/10bb9881254cd043a829ff30e98402d667b8da2c) - rebuild for zlib 1.4-r0 (CVE-2026-4738) *(commit by [@visibilityspots](https://github.com/visibilityspots))*
- [`3312758`](https://github.com/visibilityspots/dockerfile-baikal/commit/3312758151f735d7119800d522c720aca258820f) - trigger the v0.13.0-3 release build *(commit by [@visibilityspots](https://github.com/visibilityspots))*


## [v0.13.0-1] - 2026-11-14
### :bug: Bug Fixes
- [`46764ee`](https://github.com/visibilityspots/dockerfile-baikal/commit/46764eeb2f93c75fc6e96295cc71c48e83ad2aac) - **image**: apk upgrade the runtime stage for Alpine security fixes *(commit by [@visibilityspots](https://github.com/visibilityspots))*

### :construction_worker: Build System
- [`3510eb8`](https://github.com/visibilityspots/dockerfile-baikal/commit/3510eb80263e337acba650e7a01e3abda66e7676) - **dependabot**: add weekly github-actions and docker updates *(PR [#1](https://github.com/visibilityspots/dockerfile-baikal/pull/1) by [@visibilityspots](https://github.com/visibilityspots))*
- [`9f42848`](https://github.com/visibilityspots/dockerfile-baikal/commit/9f428489f6b0c0b0e83f1292d897c94761c248c5) - test pull requests *(commit by [@visibilityspots](https://github.com/visibilityspots))*


## [v0.12.1-1] - 2026-10-09
### :boom: BREAKING CHANGES
- due to [`1fdf24b`](https://github.com/visibilityspots/dockerfile-baikal/commit/1fdf24b88e92ab28506c1e9571d3815a4a0ab8e6) - run on Alpine with php-fpm 8.4 instead of ckulka's Debian runtime *(commit by [@visibilityspots](https://github.com/visibilityspots))*:

  ckulka's environment switches (APPLY_HOME_ASSISTANT_FIX,  
  BAIKAL_SKIP_CHOWN, msmtp) are gone; php-fpm runs as the baikal user.


### :sparkles: New Features
- [`1fdf24b`](https://github.com/visibilityspots/dockerfile-baikal/commit/1fdf24b88e92ab28506c1e9571d3815a4a0ab8e6) - run on Alpine with php-fpm 8.4 instead of ckulka's Debian runtime *(commit by [@visibilityspots](https://github.com/visibilityspots))*

## [v0.12.1] - 2026-10-09
### :boom: BREAKING CHANGES
- due to [`ec4bb2e`](https://github.com/visibilityspots/dockerfile-baikal/commit/ec4bb2e834b5b637f46d2765a51f443b46ccb3d4) - build Baikal 0.12.1 from the upstream release *(commit by [@visibilityspots](https://github.com/visibilityspots))*:

  an existing 0.10.1 install redirects DAV requests to the  
  upgrade wizard at /admin/install/ until it has been run once.


### :sparkles: New Features
- [`ec4bb2e`](https://github.com/visibilityspots/dockerfile-baikal/commit/ec4bb2e834b5b637f46d2765a51f443b46ccb3d4) - build Baikal 0.12.1 from the upstream release *(commit by [@visibilityspots](https://github.com/visibilityspots))*

### :wrench: Chores
- [`fb26920`](https://github.com/visibilityspots/dockerfile-baikal/commit/fb269205a83eb2efa1f50a7670a878b274491fb6) - **deps**: update actions/checkout action to v6 *(commit by [@renovate[bot]](https://github.com/apps/renovate))*
- [`8359916`](https://github.com/visibilityspots/dockerfile-baikal/commit/8359916b3d586d89542926d1e354bb706554761a) - **deps**: update docker/login-action action to v4 *(commit by [@renovate[bot]](https://github.com/apps/renovate))*
- [`0592865`](https://github.com/visibilityspots/dockerfile-baikal/commit/0592865a684489f524f036110d3814ae640a099d) - **deps**: update docker/setup-qemu-action action to v4 *(commit by [@renovate[bot]](https://github.com/apps/renovate))*
- [`0758de2`](https://github.com/visibilityspots/dockerfile-baikal/commit/0758de2a5fc816a7d01a68de93fa7dbf3d299404) - **deps**: update docker/setup-buildx-action action to v4 *(commit by [@renovate[bot]](https://github.com/apps/renovate))*
- [`5ce1f78`](https://github.com/visibilityspots/dockerfile-baikal/commit/5ce1f7877a84f7bf0309037e22007802c77d6038) - **deps**: update docker/build-push-action action to v7 *(commit by [@renovate[bot]](https://github.com/apps/renovate))*
- [`be01234`](https://github.com/visibilityspots/dockerfile-baikal/commit/be012344560960878f357cae123942c8c5f6fb8b) - **deps**: update docker/metadata-action action to v6 *(commit by [@renovate[bot]](https://github.com/apps/renovate))*


## 0.10.1 (2024-11-19)

### Fix

- **postgres**: added php postgres driver

## 0.10.0 (2024-11-18)

### Feat

- **deps**: update ckulka/baikal docker tag to v0.10.1

## 0.9.5 (2024-04-26)

### Fix

- **renovate**: update commit prefix

## 0.9.4 (2023-12-31)

### Fix

- bump to 0.9.4
- **docker**: wrong order in entrypoint folder

## 0.9.3+msmtp (2023-10-31)

## 0.9.3 (2023-09-18)

### Fix

- https://github.com/sabre-io/dav/issues/1318
[v0.12.1]: https://github.com/visibilityspots/dockerfile-baikal/compare/0.10.1...v0.12.1
[v0.12.1-1]: https://github.com/visibilityspots/dockerfile-baikal/compare/v0.12.1...v0.12.1-1
[v0.13.0-1]: https://github.com/visibilityspots/dockerfile-baikal/compare/v0.13.0...v0.13.0-1
[v0.13.0-3]: https://github.com/visibilityspots/dockerfile-baikal/compare/v0.13.0-1...v0.13.0-3
[v0.13.1-1]: https://github.com/visibilityspots/dockerfile-baikal/compare/v0.13.0-3...v0.13.1-1
[v0.13.1-2]: https://github.com/visibilityspots/dockerfile-baikal/compare/v0.13.1-1...v0.13.1-2
[v0.13.1-3]: https://github.com/visibilityspots/dockerfile-baikal/compare/v0.13.1-2...v0.13.1-3
[v0.13.1-4]: https://github.com/visibilityspots/dockerfile-baikal/compare/v0.13.1-3...v0.13.1-4
