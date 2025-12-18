Executable Hunter

Description:
Executable Hunter is a filesystem forensic Bash utility designed to identify
executables that have no package lineage or installation metadata.

It searches the entire filesystem for executable files (ELF binaries, shell
scripts, and any file with execute permissions) and flags those that:

- Are not owned by any known package (dpkg or rpm)
- Have no install history or package references
- Appear to exist without administrative or distribution paperwork

This tool operates on the principle that legitimate software almost always
leaves traces: package manifests, install logs, ownership metadata, or system
records. Executables without these indicators deserve scrutiny.

Why Executable Hunter Exists

Modern systems are noisy. Malware, persistence mechanisms, red-team implants,
and misconfigured binaries often hide in plain sight by avoiding standard
installation paths.

Executable Hunter focuses on absence rather than presence:
- Not “not signed”.
- Not “unknown”.
- Simply undocumented.

This makes it especially effective for:
- Post-compromise investigations.
- Blue-team forensic sweeps.
- System integrity audits.
- Detecting manually dropped or staged executables.

What the Script Does

1. Scans the entire filesystem for executable files.
2. Excludes virtual and transient paths (proc, sys, dev, run).
3. Queries the system package manager (dpkg or rpm).
4. Filters out any executable with known package ownership.
5. Collects extensive metadata for remaining files.
6. Displays results in a color-coded terminal table.
7. Logs all output to a timestamped .txt file.
8. Makes the log file immutable using chattr.

Collected Metadata

For each qualifying executable, Executable Hunter records:

- Full filesystem path.
- File owner.
- Group.
- Permission bits.
- File size (KB).
- Last modification timestamp.
- Filesystem mount point.
- SHA256 hash.
- File type (from file command).

Color Coding (Terminal Output)

- GREEN   : Non-root owned executables
- YELLOW  : Root-owned executables
- RED     : ELF binaries (highest scrutiny)

Requirements

- Linux operating system.
- Bash shell.
- Root privileges (recommended).
- One of the following package managers:
  - dpkg (Debian/Ubuntu-based systems).
  - rpm  (RHEL/Fedora-based systems).

Required tools:
- find
- stat
- file
- sha256sum
- chattr

Usage

1. Make the script executable: chmod +x executablehuter.sh

2. Run as root for full filesystem visibility: sudo ./executablehuter.sh

3. Review terminal output and the generated log file in the
   current working directory.

Log File Behavior

- The log file is named using a timestamp.
- All terminal output is mirrored exactly into the log.
- The log file is made immutable (chattr +i).

To modify or delete the log file later:

   sudo chattr -i <logfile>

Warnings & Performance Notes

- Full filesystem scans can take significant time.
- Large systems may produce extensive output.
- False positives are possible (custom admin scripts, local builds).
- Review results carefully before taking action.

Legal Disclaimer

Executable Hunter is provided "as is", without warranty of any kind, express or
implied. The authors and contributors assume no responsibility for misuse,
damage, data loss, system disruption, or legal consequences arising from the
use of this tool.

This software is intended for lawful purposes only, including system
administration, security auditing, education, and defensive research on systems
you own or are explicitly authorized to test.

Unauthorized use of this tool on systems without permission may violate local,
national, or international laws. You are solely responsible for ensuring
compliance with all applicable regulations.

By using Executable Hunter, you agree that you understand these risks and
accept full responsibility for your actions.