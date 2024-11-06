// In user/pritest.c
#include "kernel/types.h"
#include "user/user.h"

int main(int argc, char* argv[]){
    int i;             // Loop control variable
    int numchild = 2;  // Number of children to create
    char *args[5];
    int pid;           // Process id returned from fork
    char childnum[10]; // String used as an arg for exec

    if (argc < 2){
        printf("Usage: pritest number_to_count_to [number_of_children]\n");
        return 0; // return zero if printing usage
    } else {
        args[1] = argv[1];  // pass the number to count to as arg
        if (argc >= 3) { // if there are going to be more than two children
            numchild = atoi(argv[2]);
        }
    }
    args[0] = "prichi";  // Set the program name to prichi
    args[2] = childnum;  // Optional child number argument
    args[3] = (char *) 0; // End of arguments

    // Now we create the child processes and exec them
    for (i=0; i<numchild; i++){
        pid = fork();
        if (pid == 0){    // Child process
            strcpy(childnum, itoa(i)); // get the child num
            exec("prichi", args);
            // If exec fails
            printf("Failed to exec prichi\n");
            exit(-1);
        }
    }
    // Wait for all children to prevent zombies
    for (i=0; i<numchild; i++) {
        wait(0);
    }
    return 0;
}

