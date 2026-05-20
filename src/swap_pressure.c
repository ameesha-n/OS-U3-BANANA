#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

#define MB (1024UL * 1024UL)

int main(void) {
    FILE *f = fopen("/proc/meminfo", "r");
    if (!f) {
        perror("fopen");
        return 1;
    }

    unsigned long memtotal_kb;
    if (fscanf(f, "MemTotal: %lu kB", &memtotal_kb) != 1) {
        fclose(f);
        fprintf(stderr, "failed to read MemTotal\n");
        return 1;
    }
    fclose(f);

    unsigned long alloc_mb = (memtotal_kb / 1024UL) * 80UL / 100UL;
    printf("Total RAM: %lu MB, allocating %lu MB (80%%)\n",
           memtotal_kb / 1024UL, alloc_mb);

    char *region = malloc(alloc_mb * MB);
    if (!region) {
        perror("malloc");
        return 1;
    }

    printf("Touching all pages...\n");
    for (unsigned long i = 0; i < alloc_mb * MB; i += 4096UL) {
        region[i] = (char)(i & 0xFFU);
    }

    printf("Done. Sleeping 5s - run 'vmstat 1' in another terminal.\n");
    printf("PID: %d\n", getpid());
    fflush(stdout);
    sleep(5);

    printf("Re-reading all pages...\n");
    volatile char sink = 0;
    for (unsigned long i = 0; i < alloc_mb * MB; i += 4096UL) {
        sink += region[i];
    }
    (void)sink;

    printf("\nMemory status:\n");
    char cmd[128];
    snprintf(cmd, sizeof(cmd),
             "grep -E 'VmRSS|VmSwap' /proc/%d/status", getpid());
    system(cmd);

    free(region);
    return 0;
}
