# gpg Cookbook CHANGELOG

This file is used to list changes made in each version of the gpg cookbook.

## [3.0.0](https://github.com/sous-chefs/gpg/compare/v2.1.1...v3.0.0) (2026-12-24)


### ⚠ BREAKING CHANGES

* Use a full primary fingerprint for keyservers and one public primary key per file. Provide an absolute public keyring path and disable keyboxd for custom keyrings.

### Features

* manage public GPG exports with verified atomic updates ([#116](https://github.com/sous-chefs/gpg/issues/116)) ([579f1a2](https://github.com/sous-chefs/gpg/commit/579f1a2e9b2df8f45d7e3f1ba71fae6e8d994792))
* verify signed releases against approved GPG signers ([#115](https://github.com/sous-chefs/gpg/issues/115)) ([db95814](https://github.com/sous-chefs/gpg/commit/db9581444d16a06c2fddf51c4f01d96c6b9d46f2))


### Bug Fixes

* validate GPG import sources and check primary fingerprints ([#114](https://github.com/sous-chefs/gpg/issues/114)) ([fc48685](https://github.com/sous-chefs/gpg/commit/fc48685cde4500546320347230264a93aaddce53))

## [2.1.1](https://github.com/sous-chefs/gpg/compare/v2.1.0...v2.1.1) (2025-10-20)


### Bug Fixes

* **ci:** Slack channel posting ([0d45190](https://github.com/sous-chefs/gpg/commit/0d45190f7327ee53ba5bf72395925c29d75887aa))

## [2.1.0](https://github.com/sous-chefs/gpg/compare/2.0.15...v2.1.0) (2025-10-20)


### Features

* Add keyserver import support and fix integration tests ([#82](https://github.com/sous-chefs/gpg/issues/82)) ([70d1b88](https://github.com/sous-chefs/gpg/commit/70d1b88a8dba62a9378f1a80fc0e331aac9c220f))


### Bug Fixes

* **ci:** Perms ([417b687](https://github.com/sous-chefs/gpg/commit/417b687a9f1f90b5f720d40bf19471b11b95dc82))
* **ci:** Update workflows to use release pipeline ([#93](https://github.com/sous-chefs/gpg/issues/93)) ([ffea8b9](https://github.com/sous-chefs/gpg/commit/ffea8b92849b3277ad4253d3dfbf1add5b7943ac))
* **release:** Add initial version to release-please config ([63c3ce3](https://github.com/sous-chefs/gpg/commit/63c3ce3700f05efc83c44e3c551aad2015f27e60))
* **release:** Revert to 2.0.15 and remove corrupted 2.0.16 release ([1d741f0](https://github.com/sous-chefs/gpg/commit/1d741f0b3350ce0b99cdb3f79ebf9dca2f7085fe))

## [2.0.16](https://github.com/sous-chefs/gpg/compare/2.0.15...v2.0.16) (2025-10-15)

* Add support for adding keys via --keyserver and --recv-keys
* Remove broken test for user public key
  * There doesn't seem to be a sensible way to set the home-directory or load the keyring for the user in the test environment
* Fix installation for Amazon Linux 2023
* Fix installation on SUSE (add missing package dependencies)
* Breaking change: only allow 1 key to be imported at a time

## 2.0.14 - *2024-12-05*

### Bug Fixes

* **ci:** Update workflows to use release pipeline ([#93](https://github.com/sous-chefs/gpg/issues/93)) ([ffea8b9](https://github.com/sous-chefs/gpg/commit/ffea8b92849b3277ad4253d3dfbf1add5b7943ac))

## 2.0.8 - *2023-05-16*

* Fix markdown formatting in the changelog
* Standardise files with files in sous-chefs/repo-management

## 2.0.7 - *2023-05-16*

* Standardise files with files in sous-chefs/repo-management

## 2.0.6 - *2023-05-03*

* Standardise files with files in sous-chefs/repo-management

## 2.0.5 - *2023-04-01*

* Standardise files with files in sous-chefs/repo-management

## 2.0.4 - *2023-03-02*

* Standardise files with files in sous-chefs/repo-management

## 2.0.3 - *2023-02-14*

* Remove delivery folder

## 2.0.2 - *2021-08-31*

* Standardise files with files in sous-chefs/repo-management

## 2.0.1 - *2021-06-01*

* Standardise files with files in sous-chefs/repo-management

## 2.0.0 - *2021-05-07*

* Update tested platforms
* Set minimum Chef version to 15.3 for unified_mode support

## 1.3.0 - *2020-12-14*

* Added support for SUSE and OpenSUSE

## 1.2.0 (2020-08-26)

* Comment out enforce_idempotency in kitchen.dokken.yml so tests work
* Update/Remove the platforms we test against
* Fix support for pinentry_mode on Ubuntu 16.04

## 1.1.0 (2020-05-14)

* resolved cookstyle error: resources/install.rb:1:36 convention: `Layout/TrailingWhitespace`
* resolved cookstyle error: resources/install.rb:1:37 refactor: `ChefModernize/FoodcriticComments`

## 1.0.1 (2020-01-26)

* Use Github Actions for testing
* Fix Ubuntu platform checks in the `gpg_key` resource
* Use true/false in the resource to simplify the types

## 1.0.0 (2019-01-26)

* Adds two new resources `gpg_install` and `gpg_key`
* Use CircleCI for testing

## 0.3.0 (2018-05-08)

* Sous Chefs will now be maintaining this cookbook. For more information on Sous Chefs see <http://sous-chefs.org/>
* This cookbook now requires Chef 12 or later
* Added a chefignore file
* Added local testing with delivery local mode
* Added Code of conduct, testing, contributing, license, and changelog files
* Added `chef_version`, `source_url`, and `issues_url` to the metadata
* Added ubuntu/debian to the metadata as supported platforms
* Updated the kitchen config to use Vagrant on common platforms
* Resolved all cookstyle / foodcritic warnings
