CC ?= gcc
CFLAGS ?= -O0 -Wall -Wextra -std=c11

SRC_DIR := src
BIN_DIR := bin

PROGRAMS := \
	layout \
	layout_pie \
	demand \
	pagemap \
	cow \
	hello_dynamic \
	hello_static \
	alloc_trace \
	fragment \
	swap_pressure \
	working_set \
	thrash

.PHONY: all clean dirs

all: dirs $(addprefix $(BIN_DIR)/,$(PROGRAMS))

dirs:
	mkdir -p $(BIN_DIR)

$(BIN_DIR)/layout: $(SRC_DIR)/layout.c | dirs
	$(CC) $(CFLAGS) -no-pie -o $@ $<

$(BIN_DIR)/layout_pie: $(SRC_DIR)/layout.c | dirs
	$(CC) $(CFLAGS) -o $@ $<

$(BIN_DIR)/demand: $(SRC_DIR)/demand.c | dirs
	$(CC) $(CFLAGS) -o $@ $<

$(BIN_DIR)/pagemap: $(SRC_DIR)/pagemap.c | dirs
	$(CC) $(CFLAGS) -o $@ $<

$(BIN_DIR)/cow: $(SRC_DIR)/cow.c | dirs
	$(CC) $(CFLAGS) -o $@ $<

$(BIN_DIR)/hello_dynamic: $(SRC_DIR)/hello.c | dirs
	$(CC) $(CFLAGS) -o $@ $<

$(BIN_DIR)/hello_static: $(SRC_DIR)/hello.c | dirs
	$(CC) $(CFLAGS) -static -o $@ $<

$(BIN_DIR)/alloc_trace: $(SRC_DIR)/alloc_trace.c | dirs
	$(CC) $(CFLAGS) -o $@ $<

$(BIN_DIR)/fragment: $(SRC_DIR)/fragment.c | dirs
	$(CC) $(CFLAGS) -o $@ $<

$(BIN_DIR)/swap_pressure: $(SRC_DIR)/swap_pressure.c | dirs
	$(CC) $(CFLAGS) -o $@ $<

$(BIN_DIR)/working_set: $(SRC_DIR)/working_set.c | dirs
	$(CC) $(CFLAGS) -o $@ $<

$(BIN_DIR)/thrash: $(SRC_DIR)/thrash.c | dirs
	$(CC) $(CFLAGS) -o $@ $<

clean:
	rm -rf $(BIN_DIR) outputs
