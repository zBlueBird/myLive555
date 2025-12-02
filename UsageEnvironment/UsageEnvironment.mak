INCLUDES = -Iinclude -I../groupsock/include
PREFIX = /usr/local
LIBDIR = $(PREFIX)/lib
##### Change the following for your environment:
# Configuration for MinGW (GCC for Windows)
# NO SSL support

# Compiler and flags (use simple command names, let PATH find them)
COMPILE_OPTS = $(INCLUDES) -I. -O2 -DSOCKLEN_T=int -DLOCALE_NOT_USED -D__MINGW32__ -DNO_OPENSSL=1 -DNO_GETIFADDRS=1 -DALLOW_RTSP_SERVER_PORT_REUSE=1
C = c
C_COMPILER = gcc.exe
C_FLAGS = $(COMPILE_OPTS) -DUSE_OUR_BZERO=1
CPP = cpp
CPLUSPLUS_COMPILER = g++.exe
CPLUSPLUS_FLAGS = $(COMPILE_OPTS) -Wall -Wno-deprecated -std=c++20
OBJ = o

# Linker
LINK = g++.exe -o 
LINK_OPTS = -L.
CONSOLE_LINK_OPTS = $(LINK_OPTS)

# Library linker
LIBRARY_LINK = ar.exe cr 
LIBRARY_LINK_OPTS = 
LIB_SUFFIX = a

# Windows libraries
LIBS_FOR_CONSOLE_APPLICATION = -lws2_32 -lwinmm
LIBS_FOR_GUI_APPLICATION = -lws2_32
MULTIMEDIA_LIBS = -lwinmm

# Executable extension
EXE = .exe
PLATFORM = Windows
##### End of variables to change

NAME = libUsageEnvironment
USAGE_ENVIRONMENT_LIB = $(NAME).$(LIB_SUFFIX)
ALL = $(USAGE_ENVIRONMENT_LIB)
all:	$(ALL)

OBJS = UsageEnvironment.$(OBJ) HashTable.$(OBJ) strDup.$(OBJ)

$(USAGE_ENVIRONMENT_LIB): $(OBJS)
	$(LIBRARY_LINK)$@ $(LIBRARY_LINK_OPTS) $(OBJS)

.$(C).$(OBJ):
	$(C_COMPILER) -c $(C_FLAGS) $<       

.$(CPP).$(OBJ):
	$(CPLUSPLUS_COMPILER) -c $(CPLUSPLUS_FLAGS) $<

UsageEnvironment.$(CPP):	include/UsageEnvironment.hh
include/UsageEnvironment.hh:	include/UsageEnvironment_version.hh include/Boolean.hh include/strDup.hh
HashTable.$(CPP):		include/HashTable.hh
include/HashTable.hh:		include/Boolean.hh
strDup.$(CPP):			include/strDup.hh

clean:
	-rm -rf *.$(OBJ) $(ALL) core *.core *~ include/*~

install: install1 $(INSTALL2)
install1: $(USAGE_ENVIRONMENT_LIB)
	  install -d $(DESTDIR)$(PREFIX)/include/UsageEnvironment $(DESTDIR)$(LIBDIR)
	  install -m 644 include/*.hh $(DESTDIR)$(PREFIX)/include/UsageEnvironment
	  install -m 644 $(USAGE_ENVIRONMENT_LIB) $(DESTDIR)$(LIBDIR)
install_shared_libraries: install1
	  ln -fs $(NAME).$(LIB_SUFFIX) $(DESTDIR)$(LIBDIR)/$(NAME).$(SHORT_LIB_SUFFIX)
	  ln -fs $(NAME).$(LIB_SUFFIX) $(DESTDIR)$(LIBDIR)/$(NAME).so

##### Any additional, platform-specific rules come here:
