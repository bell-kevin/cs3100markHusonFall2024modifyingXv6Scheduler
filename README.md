<a name="readme-top"></a>

# Program - Modifying the XV6 Scheduler

THIS IS AN XV6 ASSIGNMENT.
Modify the XV6 Scheduler
Purpose:

To modify the CPU scheduler in Xv6 by converting the current Round-Robin scheduler to a priority queue scheduler.  Also, to use the program from the homework to create a new program that will test the priority queue scheduler.
Skills needed: 

Ability to use an array as a queue using a structure, to create an array of these queues, and to modify the scheduler to use the priority queue instead of the current Round-Robin method of scheduling.  This can be done using the following steps:

    Modify the process structure to include a priority field
    Add system calls to change and get the priority of a process
    Modify the program from the homework for testing the Xv6 scheduler to 
        Test the system calls
        Change the driver/child programs from your homework to set the priority of each child process to a different priority (for example, use the child number modulo the number of priorities as the new child process priority
    Add code to the proc.c file that creates a priority queue and the functions to manage it
    Replace the original scheduler with the new scheduler and test using the new driver and child programs

The existing scheduler in Xv6 is a Round-Robin (RR) scheduler. On each timer interrupt, the interrupt handler switches to the kernel scheduler, which then selects the next available process to run. This scheduler, while simple, is too primitive to do anything interesting.

Make copies of the programs from the homework to test the scheduler and add priority functions... 
Priority Queue Scheduler

You'll implement an advanced scheduler that schedules processes based on their priorities. Each process has a priority, and the scheduler always picks the process with the highest priority. The scheduler does RR scheduling for processes with equal priorities. Note: to simplify the assignment, assume all processes are single-threaded.

First, add a field to the proc structure in kernel/proc.h of type int and called priority.  This is almost identical to what we did for the magic field in the cpu structure.

To implement this scheduler you will need to implement the following system calls:

    int nice(int incr);

    int getpri(void);

    int setpri(int new_priority);

Your scheduler will support five (I strongly recommend adding a #define directive to the kernel/param.h file,   #define   NUMPRI   5    and then using that symbol in all your code, never use 5 by itself) possible priority classes, identified by integers 0, 1, 2, 3, 4. The smaller the integer, the higher the priority. For example, 0 represents the highest priority.  nice(incr) system call increases or decreases the priority of the current process by incr. The argument incr may be either positive or negative. For example, if the priority of the current process is 1, and after calling nice(1), the priority will become 2. The system call, nice(incr), should return 0 only when it successfully increases or decreases the priority of the current process, and should return -1 and print an error message (use printf) if the priority is outside the priority range [0, NUMPRI] or upon any other failures.

The system call getpri() returns the priority of the current process, and setpri(new_priority) sets new priority for the current process. setpri. The latter should return 0 only if it successfully sets the priority to a value, and should return -1 otherwise. You should perform error checking to ensure the new priority value is in the range [0, NUMPRI]and print an error message if it is not.

Your implementation must satisfy the following requirements:

Your scheduler uses multiple queues of processes.  Each queue is associated with a priority class, and it contains all processes with this priority. Only the processes in the RUNNABLE state should be in one of the ready queues. On each timer interrupt or when the current process yields the CPU (e.g., via a call to yield()), the scheduler puts the current process to the back of the corresponding queue. It then schedules the process from the front of the ready queue with the highest priority. If the ready queue with the highest priority is empty, the scheduler goes to the next queue, and so on.

Your queues should only store processes in the RUNNABLE state. For example, if a process calls sleep(), it should not be placed in the ready queue, until it is awakened. The scheduler should put processes just created or awakened at the back of the corresponding ready queue.  Search for a string like "->state = RUNNABLE" to find where you need to enqueue processes.

The init process has priority 0 when it is spawned. When a process calls fork(), the child process should inherit the priority of the parent process.

Note that to simplify this assignment, you do not need to implement per-CPU ready queues, only one queue for all CPUs. You may use any or no data structure to make it work. There are many ways (some more or less efficient than others) that I have seen that succeed. Based on the time to process the queues, I recommend a statically declared array of queues, where the priority is used to determine which queue to use. Your homework using an array as a queue provides an example of how to implement a queue using a static array structure.

If you need a place to start looking to change the scheduler, look in the proc.c file.

Here is an image of the changes I made to proc.c in my solution (the code for the prototype functions is at the end of the file).  NOTE: I changed the size of ptable to allow for a larger number of processes to run.  proc contains the actual process structures, while the queues used for scheduling only contain pointers to  proc entries.

This code from proc.c, changes the ptable by multiplying NPROC by NUMPRI to determine the number of ptable entries. It then declares a structure "que" with integers head, tail, and count, and an array for NPROC pointers to the proc structure in the proc.h file. It next declares an array the the structure "que" named "queues" with NUMPRI elements. This is followed by function prototypes for init, isempty, isfull, enqueue, and dequeue for the que structures.
Pseudocode for the scheduler (all of this goes inside the infinite loop):

    set interrupts on              (existing code)
    set integer pri to 0
    while pri is less than NUMPRI
        if the queue at priority pri is empty
            increment pri
        else
            set p to the result of dequeue(pri)
            acquire the lock (p->lock)(existing code)
            set p->state to RUNNING   (existing code)
            set pri to NUMPRI + 1 (we found a process)
            store p in cpu->proc      (existing code)
            switch the context        (existing code)
            store zero in cpu->proc   (existing code)
            release the process lock  (existing code)
    if pri == NUMPRI, there is no process 
        wait for an interrupt        (existing code)

Be sure to initialize the queues in userinit.  Set the priority of the first process to zero in userinit, copy the parent priority to the child process in fork, and enqueue a process every time its state is set to RUNNABLE.
Modifying the code from the scheduler testing homework

We need to change rrtest.c and forkchi.c so that they test  priorities and clearly print higher priority processes before lower priority ones.  Make a copy of the rrtest.c file named pritest.c.  Likewise,  forkChild.c  should be copied to a new file, prichi.c.  After modification, these programs should set the priority of the child process to the appropriate level as one of the the first actions (before printing out the sequence of numbers).

When you run pritest the behavior of the program should now be different from rrtest - specifically, instead of the low priority and high priority processes interleaving their output the high priority process should print first then the low priority process should print. To do this you will need to take out the sleep function call in prichi.c.
What to turn in

You will turn in a zip file of your Xv6 directory.  If you downloaded a git repository, type "rm -rf .*" to remove the git files. Type "make clean" command then compress the directory - either zip it or tar it - and turn the compressed file in to canvas.

Before turning in your project zip file, uncompress the file in another directory and test it. Testing the file you turn in will prevent many of the problems that can reduce your grade.

 
XV6 Scheduler		
XV6 Scheduler
Criteria	Ratings	Pts
XV6 compiles and loads in qemu
	
5 pts
Full Marks
2.5 pts
Minor errors, fixed in about 30 seconds
0 pts
No Marks
	
/ 5 pts
rrtest exists and runs
	
5 pts
Full Marks
2.5 pts
minor logic errors
0 pts
No Marks
	
/ 5 pts
The priority testing program allows the user to enter both a number of children and the number to count to, providing a usage statement if there are too few arguments to function
view longer description
	
10 pts
Full Marks
7 pts
minor errors with command line arguments
0 pts
No Marks
	
/ 10 pts
The code in the priority testing program uses fork, exec
	
15 pts
Full Marks
10 pts
Minor errors in parameters for exec
0 pts
No Marks
	
/ 15 pts
The rrtest and forkchi programs must be present and work properly.
	
10 pts
Full Marks
5 pts
Processes print, but output not interspersed.
0 pts
No Marks
	
/ 10 pts
Three new system calls are created and work
view longer description
	
20 pts
Full Marks
System calls are implemented and work properly
15 pts
Mostly working
All three system calls are implemented and those used are working properly, with minor errors in the non-used function(s)
12 pts
One system call not implemented or functional
one of the three system calls was not implemented or has major errors preventing proper functioning (for example, function headers only with no change to process state).
5 pts
Two functions not functioning properly
Two of the system calls have major errors preventing their proper functioning
0 pts
No Marks
	
/ 20 pts
Priority queue testing program uses system calls
view longer description
	
10 pts
Full Marks
Test programs actually tests scheduler functionality
5 pts
Calls to implemented sytem calls not completely tested
Program fails to test all three implemented system calls, only setting priority using one system call and not demonstrating functionality of the other two system calls.
0 pts
Test program does not provide output that demonstrates the functionality of the priority queue scheduler (no process priority printed by child) or forced synchronization due to driver program logic
	
/ 10 pts
Scheduler process changed to use priority queues
view longer description
	
25 pts
Full Marks
Scheduler properly implements a priority queue scheduler.
20 pts
Scheduler functions, but is unstable or doesn't enforce priority
Scheduler changed to priority queue, but implementation is unstable or results in no discernible performance difference from the single priority round-robin scheduler.
10 pts
Priority queues implemented but scheduler not modified.
0 pts
Test program does not test system calls
	
/ 25 pts
Total Points: 

balloc: first 879 blocks have been allocated
balloc: write bitmap block at sector 45
qemu-system-riscv64 -machine virt -bios none -kernel kernel/kernel -m 128M -smp 1 -nographic -global virtio-mmio.force-legacy=false -drive file=fs.img,if=none,format=raw,id=x0 -device virtio-blk-device,drive=x0,bus=virtio-mmio-bus.0

xv6 kernel is booting

init: starting sh

$ pritest 10 5

Child 0 set to priority 0

Child 0 is running with priority 0

Child: 0	Count: 1

Child: 0	Count: 2

Child: 0	Count: 3

Child: 0	Count: 4

Child: 0	Count: 5

Child: 0	Count: 6

Child: 0	Count: 7

Child: 0	Count: 8

Child: 0	Count: 9

Child: 0	Count: 10

Child 3 set to priority 3

Child 1 set to priority 1

Child 1 is running with priority 1

Child: 1	Count: 1

Child: 1	Count: 2

Child: 1	Count: 3

Child: 1	Count: 4

Child: 1	Count: 5

Child: 1	Count: 6

Child: 1	Count: 7

Child: 1	Count: 8

Child: 1	Count: 9

Child: 1	Count: 10

Child 2 set to priority 2

Child 2 is running with priority 2

Child: 2	Count: 1

Child: 2	Count: 2

Child: 2	Count: 3

Child: 2	Count: 4

Child: 2	Count: 5

Child: 2	Count: 6

Child: 2	Count: 7

Child: 2	Count: 8

Child: 2	Count: 9

Child: 2	Count: 10

Child 3 is running with priority 3

Child: 3	Count: 1

Child: 3	Count: 2

Child: 3	Count: 3

Child: 3	Count: 4

Child: 3	Count: 5

Child: 3	Count: 6

Child: 3	Count: 7

Child: 3	Count: 8

Child: 3	Count: 9

Child: 3	Count: 10

Child 4 set to priority 4

Child 4 is running with priority 4

Child: 4	Count: 1

Child: 4	Count: 2

Child: 4	Count: 3

Child: 4	Count: 4

Child: 4	Count: 5

Child: 4	Count: 6

Child: 4	Count: 7

Child: 4	Count: 8

Child: 4	Count: 9

Child: 4	Count: 10

$ 


--------------------------------------------------------------------------------------------------------------------------
== We're Using GitHub Under Protest ==

This project is currently hosted on GitHub.  This is not ideal; GitHub is a
proprietary, trade-secret system that is not Free and Open Souce Software
(FOSS).  We are deeply concerned about using a proprietary system like GitHub
to develop our FOSS project. I have a [website](https://bellKevin.me) where the
project contributors are actively discussing how we can move away from GitHub
in the long term.  We urge you to read about the [Give up GitHub](https://GiveUpGitHub.org) campaign 
from [the Software Freedom Conservancy](https://sfconservancy.org) to understand some of the reasons why GitHub is not 
a good place to host FOSS projects.

If you are a contributor who personally has already quit using GitHub, please
email me at **bellKevin@pm.me** for how to send us contributions without
using GitHub directly.

Any use of this project's code by GitHub Copilot, past or present, is done
without our permission.  We do not consent to GitHub's use of this project's
code in Copilot.

![Logo of the GiveUpGitHub campaign](https://sfconservancy.org/img/GiveUpGitHub.png)

<p align="right">(<a href="#readme-top">back to top</a>)</p>
