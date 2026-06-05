# Numworks Linux C development template
Made for a variety of reasons, including the absolute pain it was to get this working.
This template is based off of the sample c program in numworks' epsilon repo.

### Warning:

This template is made specifically for linux through much frankensteining, do not expect things to work perfectly.
This probably isn't portable at all.I only tested this with linux.
The makefile assumes the simulator is in PATH, for compatibility reasons.
The makefile is a mess and it's been tweaked specifically for linux usage. I therefore omitted all code for other simulators (In theory you can still compile for real devices just fine), said omissions are marked by a comment saying `LINUX ASSUMPTION` or `NON-WEB ASSUMPTION`

## Prerequisites

I am somewhat unsure but I think these are the biggest ones:

- `nwlink` (from npm) (Includes the library you'll be using)

- `arm-none-eabi-gcc`
- `arm-none-eabi-newlib` (these two are only for developing for the device proper.)


## Usage

### Actually developing an app

if you run `nwlink view-eadk-h` you open the header file for the library, it's hopefully self-explanatory enough but there are samples online for extra help. I was wondering where external_data was stored, turns out it's linked to the program either on runtime (you select it in the Makefile) or when uploading to a calculator.
- *Pro tip:* at least on the simulator, you need to poll for input or the window just won't work properly.

### Compiling for simulator
Default platform is simulator
- `make PLATFORM=simulator` Compiles program into an nwb file for simulator

- `make PLATFOMR=simulator run` Compiles program then runs it in the simulator

### Compiling for numworks calculator
- `make PLATFORM=device` compiles the program into an nwa file for upload

- `make PLATFORM=device run` compiles the program and uploads to a plugged in calculator

# Bonus: How to compile your own simulator

The resources I found were kind of a pain so I'll put it here:

### Clone the repo

``` sh
~ $ git clone https://github.com/numworks/epsilon.git  
~ $ cd epsilon  
```
### IMPORTANT: Fix the setup script
I really struggled with this, the setup script has its issues and *you* gotta fix it.
	- Change package manager to your package manager of choice (it's set as apt internally)
	- Change clang15-format to whatever clang format your distro has, none of the devices I compiled on (fedora and debian) had the original in their repo

TLDR on what the script does does: Installs dependencies and creates the pip environment needed for the compilation (idk either)

### Run the setup script 

```sh
~/epsilon $ chmod +x tools/setup.sh
~/epsilon $ ./tools/setup.sh --only-simulator
```

( `--only-simulator` makes you not install the arm gcc, it's like 1gb and you aren't using it right now)

### Compile the simulator

```sh
~/epsilon $ cd epsilon
~/epsilon/epsilon $ make PLATFORM=linux epsilon.bin
```

The final `epsilon.bin` file is your simulator, it's an executable which, by default runs the standard os, fortunately it has a `--help` option for further information

## Problems I encountered

- I accidentally ran make in the root epsilon folder, i think this makes a bugged .venv folder or something I'm honestly not sure
- I assumed g++ was installed when it apparently wasn't, very stupid mistake but still
- Pay close attention to where each command is being ran, the process is finnicky about that

