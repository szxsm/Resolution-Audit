#define _GNU_SOURCE
#include <unistd.h>
#include <sys/syscall.h>
#include <sys/socket.h>
#include <linux/seccomp.h>
#include <errno.h>
extern void *seccomp_init(unsigned);
extern int seccomp_rule_add(void*,unsigned,int,unsigned);
extern int seccomp_load(void*);
__attribute__((constructor)) static void guard(void){
 int calls[]={SYS_execve,SYS_execveat,SYS_socket,SYS_socketpair,SYS_unshare,SYS_setns,SYS_mount,SYS_ptrace,SYS_bpf,SYS_io_uring_setup,SYS_process_vm_writev,SYS_pidfd_getfd,SYS_open_by_handle_at};
 void *ctx=seccomp_init(SECCOMP_RET_ALLOW);
 if(!ctx)_exit(101);
 for(unsigned i=0;i<sizeof calls/sizeof *calls;i++)
  if(seccomp_rule_add(ctx,SECCOMP_RET_ERRNO|EPERM,calls[i],0))_exit(102);
 if(seccomp_load(ctx))_exit(103);
 char *argv[]={"/bin/id",NULL};
 if(execve(argv[0],argv,NULL)!=-1||errno!=EPERM)_exit(104);
 if(syscall(SYS_execveat,-100,argv[0],argv,NULL,0)!=-1||errno!=EPERM)_exit(105);
 if(socket(AF_INET,SOCK_STREAM,0)!=-1||errno!=EPERM)_exit(106);
 const char ok[]="guard: execve execveat socket denied EPERM\n";
 write(2,ok,sizeof ok-1);
}
