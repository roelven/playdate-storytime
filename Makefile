# make          bouwt build/Verhalenmachine.pdx
# make run      bouwt en opent hem in de Simulator
# make zip      bouwt build/Verhalenmachine.zip om te sideloaden
# make test     test de verhaalmotor en de relay
# make simulate speelt het spel automatisch in de Simulator (alleen Linux, met xvfb en xdotool)
# make ai HOST=192.168.1.20  zet de AI-verteller klaar op je thuisnetwerk: maakt het geheim en de instellingen
# make relay    start de relay op deze computer
# make vergelijk maakt 10 AI-verhalen naast 10 ingebouwde, om blind te kiezen (kost echt geld bij Anthropic)
# make clean    gooit build/ weg

# SDK zoeken: PLAYDATE_SDK_PATH, dan ~/.Playdate/config, dan de standaardplek op de Mac
ifeq ($(strip $(PLAYDATE_SDK_PATH)),)
PLAYDATE_SDK_PATH := $(shell sed -n 's/^SDKRoot[[:space:]]*//p' "$$HOME/.Playdate/config" 2>/dev/null | head -1)
endif
ifeq ($(strip $(PLAYDATE_SDK_PATH)),)
PLAYDATE_SDK_PATH := $(HOME)/Developer/PlaydateSDK
endif
export PLAYDATE_SDK_PATH

PDX := build/Verhalenmachine.pdx
LUA ?= $(shell command -v lua5.4 || echo lua)

.PHONY: build run zip test simulate vergelijk ai relay
build:
	@test -x "$(PLAYDATE_SDK_PATH)/bin/pdc" || { echo "Playdate SDK niet gevonden in $(PLAYDATE_SDK_PATH). Zet PLAYDATE_SDK_PATH."; exit 1; }
	@mkdir -p build
	"$(PLAYDATE_SDK_PATH)/bin/pdc" Source $(PDX)

run: build
ifeq ($(shell uname),Darwin)
	open $(PDX)
else
	"$(PLAYDATE_SDK_PATH)/bin/PlaydateSimulator" $(PDX)
endif

zip: build
	rm -f build/Verhalenmachine.zip
	cd build && zip -qr Verhalenmachine.zip Verhalenmachine.pdx

test:
	$(LUA) tests/story_test.lua
	cd relay && { test -d node_modules || npm ci; } && npm test

simulate:
	@mkdir -p build
	@for m in kies typ live uitval opname toetsen; do \
		{ tests/simulate.sh $$m > build/$$m.log 2>&1 && echo "goed: $$m" || { echo "MIS:  $$m (zie build/$$m.log)"; touch build/mis; }; } & \
	done; wait; if [ -e build/mis ]; then rm build/mis; exit 1; fi

vergelijk:
	cd relay && { test -d node_modules || npm ci; } && $(if $(MODEL),MODEL=$(MODEL)) node vergelijk.mjs

# HOST is het adres van de computer waar de relay draait, zoals de Playdate het ziet
ai:
	@test -n "$(HOST)" || { echo "Geef het adres van deze computer mee: make ai HOST=192.168.1.20"; exit 1; }
	@test -s relay/.env || { umask 077; echo "RELAY_TOKEN=$$(openssl rand -hex 24)" > relay/.env; }
	@umask 077; . relay/.env; printf '{ "host": "%s", "port": %s, "ssl": false, "token": "%s" }\n' "$(HOST)" "$${PORT:-8787}" "$$RELAY_TOKEN" > Source/data/relay.json
	@echo "Klaar. Start nu de relay (make relay) en bouw het spel (make zip)."

relay:
	@test -s relay/.env || { echo "Draai eerst: make ai HOST=..."; exit 1; }
	cd relay && { test -d node_modules || npm ci; } && node --env-file=.env server.mjs

.PHONY: clean
clean:
	rm -rf build
