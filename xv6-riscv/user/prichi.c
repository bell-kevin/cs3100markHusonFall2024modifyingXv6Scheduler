// prichi.c - Child process for testing the priority scheduler in XV6

#include "kernel/types.h"
#include "user/user.h"
#include "kernel/fcntl.h"  // Include fcntl.h for open flags

#define NUMPRI 5         // Define NUMPRI to match your kernel's definition
#define BUFFER_SIZE 128  // Adjust as needed for your output strings

// Function prototypes
void itoa_custom(int n, char *s);
void strcat_custom(char *dest, const char *src);

// Console lock functions using mkdir and unlink
void acquire_console_lock() {
    while (mkdir("console.lock") < 0) {
        // Wait and retry
        sleep(1);
    }
}

void release_console_lock() {
    unlink("console.lock");
}

int
main(int argc, char *argv[])
{
    int count = 0;    // Variable to count up to
    int i;            // Loop control variable
    int childid = 0;  // Child number or process ID

    if (argc < 2) {  // No number to count to; print an error
        printf("Usage: prichi num_to_count_to [child_number]\n");
        exit(-1);    // Exit with error code
    } else if (argc > 2) { // Optional child number is provided
        childid = atoi(argv[2]); // Convert the string to int
    } else {
        childid = getpid();  // Use process ID if no child number provided
    }
    count = atoi(argv[1]);   // Get the number to count to as an integer

    // Set the priority of the process
    int priority = childid % NUMPRI;  // Assign priority based on child number
    if (setpri(priority) < 0) {
        acquire_console_lock();
        printf("Failed to set priority for child %d\n", childid);
        release_console_lock();
        exit(-1);
    } else {
        // Acquire lock before printing
        acquire_console_lock();
        printf("Child %d set to priority %d\n", childid, getpri());
        release_console_lock();
    }

    // Optionally, print the current priority
    acquire_console_lock();
    printf("Child %d is running with priority %d\n", childid, getpri());
    release_console_lock();

    // Prepare to build output lines in a buffer
    char buffer[BUFFER_SIZE];
    char childid_str[12];  // Buffer to hold string representation of childid
    char count_str[12];    // Buffer to hold string representation of count
    int fd = 1;  // File descriptor for stdout

    // Loop to print counts
    for (i = 1; i <= count; i++) {
        // Convert integers to strings
        itoa_custom(childid, childid_str);
        itoa_custom(i, count_str);

        // Build the output string manually
        buffer[0] = '\0';  // Initialize buffer to empty string
        strcat_custom(buffer, "Child: ");
        strcat_custom(buffer, childid_str);
        strcat_custom(buffer, "\tCount: ");
        strcat_custom(buffer, count_str);
        strcat_custom(buffer, "\n");

        // Acquire lock before writing
        acquire_console_lock();
        write(fd, buffer, strlen(buffer));
        // Release lock after writing
        release_console_lock();
    }

    exit(0);  // Exit successfully
}

// Function to convert an integer to a string (itoa_custom)
void itoa_custom(int n, char *s) {
    int i = 0;
    int is_negative = 0;

    if (n == 0) {
        s[i++] = '0';
    } else {
        if (n < 0) {
            is_negative = 1;
            n = -n;
        }
        // Generate digits in reverse order
        while (n > 0) {
            s[i++] = n % 10 + '0';
            n /= 10;
        }
        if (is_negative) {
            s[i++] = '-';
        }
    }
    s[i] = '\0';

    // Reverse the string
    int start = 0;
    int end = i - 1;
    char temp;
    while (start < end) {
        temp = s[start];
        s[start] = s[end];
        s[end] = temp;
        start++;
        end--;
    }
}

// Function to concatenate two strings (strcat_custom)
void strcat_custom(char *dest, const char *src) {
    // Find the end of dest
    while (*dest) dest++;
    // Copy src to dest
    while ((*dest++ = *src++));
}

