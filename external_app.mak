# Configuration
Q ?= @
PLATFORM ?= simulator

# Verbose
ifeq ("$(origin V)", "command line")
  ifeq ($(V),1)
    Q=
  endif
endif

# Host detection
ifndef HOST
  ifeq ($(OS),Windows_NT)
    HOST = windows
  else
    uname_s := $(shell uname -s)
    ifeq ($(uname_s),Darwin)
      HOST = macos
    else ifeq ($(uname_s),Linux)
      HOST = linux
    else
#       $(error Your OS wasn't recognized, please manually define HOST. For instance, 'make HOST=windows' 'make HOST=linux' 'make HOST=macos')
    endif
  endif
endif

# Providing PLATFORM=simulator will automatically select the host platform.
ifneq ($(filter simulator host,$(PLATFORM)),)
  override PLATFORM := $(HOST)
endif

ifeq ($(PLATFORM),device)
  PLATFORM_CATEGORY = device
else ifeq ($(PLATFORM),web)
  PLATFORM_CATEGORY = web
else
  PLATFORM_CATEGORY = simulator
endif

SIMULATORS_DIR = .

ifeq ($(PLATFORM),device)
  CC = arm-none-eabi-gcc
  CXX = arm-none-eabi-g++
  LINK_GC = 1
  LTO = 1
else
  LIBS =
  LD_DYNAMIC_LOOKUP_FLAG = -Wl,-undefined,dynamic_lookup

  # LINUX ASSUMPTION
    CC = gcc
    CXX = g++
    GDB = gdb --args
    SIMULATOR_FILENAME := epsilon.bin

  LINK_GC = 0
  LTO = 0
  SIMULATOR ?= $(SIMULATOR_FILENAME)
endif

NWLINK = npx --yes -- nwlink
BUILD_DIR = $(OUTPUT_DIR)/$(PLATFORM)

define object_for
  $(addprefix $(BUILD_DIR)/,$(addsuffix .o,$(basename $(1))))
endef


CFLAGS = $(shell $(NWLINK) eadk-cflags-$(PLATFORM_CATEGORY)) -MMD -MP

# NON-WEB ASSUMPTION
LDFLAGS = $(shell $(NWLINK) eadk-ldflags-$(PLATFORM_CATEGORY))


CXXFLAGS = $(CFLAGS) -std=c++11 -fno-exceptions -Wno-nullability-completeness -Wall -ggdb

ifeq ($(PLATFORM),device)
  CXXFLAGS += -Os
  LDFLAGS += --specs=nano.specs
  # LDFLAGS += --specs=nosys.specs # Alternatively, use full-fledged newlib
else
  CXXFLAGS += -O0 -g
  LDFLAGS += $(LD_DYNAMIC_LOOKUP_FLAG)

  # NON-WEB ASSUMPTION
endif

ifeq ($(LINK_GC),1)
  CXXFLAGS += -fdata-sections -ffunction-sections
  LDFLAGS += -Wl,-e,main -Wl,-u,eadk_app_name -Wl,-u,eadk_app_icon -Wl,-u,eadk_api_level
  LDFLAGS += -Wl,--gc-sections
endif

ifeq ($(LTO),1)
  CXXFLAGS += -flto -fno-fat-lto-objects
  CXXFLAGS += -fwhole-program
  CXXFLAGS += -fvisibility=internal
  LDFLAGS += -flinker-output=nolto-rel
endif

# External data
ifdef EXTERNAL_DATA
  ifeq ($(PLATFORM),device)
    EXTERNAL_DATA_INPUT = --external-data $(EXTERNAL_DATA)
# NON-WEB ASSUMPTION

  else
    EXTERNAL_DATA_INPUT = --nwb-external-data $(EXTERNAL_DATA)
  endif
else
  EXTERNAL_DATA =
  EXTERNAL_DATA_INPUT =
endif

ifeq ($(PLATFORM),device)

.PHONY: build
build: $(BUILD_DIR)/$(APP_NAME).nwa

.PHONY: run
run: $(BUILD_DIR)/$(APP_NAME).nwa $(EXTERNAL_DATA)
	@echo "INSTALL $<"
	$(Q) $(NWLINK) install-nwa $(EXTERNAL_DATA_INPUT) $<

$(BUILD_DIR)/%.bin: $(BUILD_DIR)/%.nwa $(EXTERNAL_DATA)
	@echo "BIN     $@"
	$(Q) $(NWLINK) nwa-bin $(EXTERNAL_DATA_INPUT) $< $@

$(BUILD_DIR)/%.elf: $(BUILD_DIR)/%.nwa $(EXTERNAL_DATA)
	@echo "ELF     $@"
	$(Q) $(NWLINK) nwa-elf $(EXTERNAL_DATA_INPUT) $< $@

$(BUILD_DIR)/$(APP_NAME).nwa: $(call object_for,$(SOURCES)) $(BUILD_DIR)/icon.o
	@echo "LD      $@"
	$(Q) $(CC) $(CXXFLAGS) $(LDFLAGS) $^ -o $@

else

.PHONY: build
build: $(BUILD_DIR)/$(APP_NAME).nwb

# MASSIVE LINUX ASSUMPTION

$(BUILD_DIR)/$(APP_NAME).nwb: $(call object_for,$(SOURCES)) $(LIBS)
	@echo "LD      $@"
	$(Q) $(CC) $(CXXFLAGS) $(call object_for,$(SOURCES)) $(LDFLAGS) -o $@

.PHONY: run
run: $(BUILD_DIR)/$(APP_NAME).nwb $(EXTERNAL_DATA)
	@echo "RUN     $<"
	$(Q) $(SIMULATOR) --nwb $< $(EXTERNAL_DATA_INPUT)

.PHONY: debug
debug: $(BUILD_DIR)/$(APP_NAME).nwb $(EXTERNAL_DATA)
	@echo "DEBUG   $<"
	$(Q) $(GDB) $(SIMULATOR) --nwb $< $(EXTERNAL_DATA_INPUT)


endif

DEPS:=$(subst .o,.d,$(call object_for, $(SOURCES)))
-include $(DEPS)

$(addprefix $(BUILD_DIR)/,%.o): %.cpp | $(BUILD_DIR)
	@echo "CC      $<"
	$(Q) $(CXX) $(CXXFLAGS) -c $< -o $@

$(addprefix $(BUILD_DIR)/,%.o): %.c | $(BUILD_DIR)
	@echo "CC      $<"
	$(Q) $(CC) $(CFLAGS) -c $< -o $@

$(BUILD_DIR)/icon.o: $(APP_ICON)
	@echo "ICON    $<"
	$(Q) $(NWLINK) png-icon-o $< $@

.PRECIOUS: $(BUILD_DIR)
$(BUILD_DIR):
	mkdir -p $@/src

# LINUX ASSUMTION

.PHONY: clean
clean:
	@echo "CLEAN"
	$(Q) rm -rf $(BUILD_DIR)
