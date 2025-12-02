.PHONY: all clean

all:
	cd liveMedia && $(MAKE)
	cd groupsock && $(MAKE)
	cd UsageEnvironment && $(MAKE)
	cd BasicUsageEnvironment && $(MAKE)

clean:
	cd liveMedia && $(MAKE) clean
	cd groupsock && $(MAKE) clean
	cd UsageEnvironment && $(MAKE) clean
	cd BasicUsageEnvironment && $(MAKE) clean
