# LegacyHID

Investigate wired USB input from the Lofree Flow 2 on early PowerPC Mac OS X. Jaguar is the first target.

The standalone Jaguar interface 2 keyboard extension is under development. The first temporary load reached module startup and exposed a linker defect. The Cube recovered, and the replacement candidate passed resolved-branch verification in Jaguar’s no-load images. A temporary 0.1.3 load passed basic keyboard input testing on Jaguar build 6C115.

- [Source releases](Upstream/README.md)
- [Pre-implementation report](Documentation/RootCauseAnalysis.md)
- [Diagnostics workflow](Diagnostics/README.md)
- [Build environment](Documentation/BuildEnvironment.md)
- [Compatibility and test matrix](Documentation/Compatibility.md)
- [Deployment and recovery](Documentation/Recovery.md)
- [Jaguar build and test candidate](Documentation/JaguarCandidate.md)
