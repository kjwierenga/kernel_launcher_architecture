/*
 * C4 model of Kernel Launcher (Structurizr DSL).
 *
 * Views: system context, containers, components of the C++ library,
 * components of the Python tuning tools, and two dynamic views.
 *
 * Based on KernelTuner/kernel_launcher at commit f925417.
 * Keep this in sync with include/kernel_launcher/ when modules change.
 */
workspace "Kernel Launcher" "C++ library that compiles CUDA kernels at run time, launches them, and selects tuned configurations from wisdom files." {

    !identifiers hierarchical

    model {
        dev = person "Application developer" "Writes a C++ application that launches CUDA kernels. Captures the kernels, tunes them, and ships the application with the tuning results."

        kl = softwareSystem "Kernel Launcher" "Compiles CUDA kernels at run time with NVRTC and launches them. Picks the best configuration from wisdom files. Captures kernel launches so that they can be tuned." {

            lib = container "kernel_launcher library" "Static library that an application links. Compiles, configures and launches kernels." "C++ (CMake)" {

                kernel = component "Kernel" "Kernel<Args...>: compiles a kernel for an explicit configuration and launches it." "kernel.h"
                wkernel = component "WisdomKernel" "Kernel whose configuration comes from a wisdom file. Compiles on the first launch. Can capture the next launch." "kernel.h, kernel.cpp"
                registry = component "Kernel registry" "KernelRegistry and IKernelDescriptor: caches one WisdomKernel for each kernel descriptor. Gives the global launch() function." "registry.h"
                pragma = component "Pragma front end" "PragmaKernel: finds #pragma kernel directives in a CUDA file and builds a KernelBuilder from them." "pragma.h, internal/"

                builder = component "Kernel builder" "KernelBuilder: blueprint of a kernel. Holds the source, template arguments, tunable parameters, block and grid size, problem size and buffers. compile() returns a KernelInstance." "builder.h"
                config = component "Config space and expressions" "ConfigSpace, Config, tunable parameters, restrictions and expressions that are evaluated at compile time and at launch time." "config.h, expr.h, value.h"
                args = component "Arguments and types" "KernelArg, TypeInfo and ProblemSize: run-time description of kernel arguments and the problem size." "arg.h, utils.h"

                wisdomsel = component "Wisdom settings and lookup" "Loads the best configuration for the device and problem size, or the default. Reads KERNEL_LAUNCHER_* variables." "wisdom.h, wisdom.cpp"
                capexport = component "Capture export" "Writes a capture (tuning specification and argument data) to the capture directory." "export.h, export.cpp"

                compiler = component "Compiler" "ICompiler and NvrtcCompiler: compile CUDA source to a module with NVRTC. Include a built-in set of CUDA headers." "compiler.h, jitsafe_headers.cpp"
                cudaw = component "CUDA wrappers" "CudaModule, CudaDevice, CudaArch, CudaContextHandle: wrappers around the CUDA driver API." "cuda.h"
                fs = component "File loader" "FileLoader and DefaultLoader: read kernel sources and header files. Search the directories in KERNEL_LAUNCHER_INCLUDE." "fs.h"

                # Relationships inside the library
                kernel -> builder "Compiles with"
                wkernel -> builder "Holds and launches with"
                wkernel -> wisdomsel "Loads the configuration and asks for captures through"
                wkernel -> compiler "Compiles with"
                registry -> wkernel "Caches"
                registry -> builder "Gets a builder from the descriptor for"
                pragma -> builder "Builds"

                builder -> config "Defines parameters and restrictions with"
                builder -> args "Reads argument types from"
                builder -> compiler "Compiles with"
                builder -> cudaw "Loads and launches modules with"

                wisdomsel -> config "Needs the config space of"
                wisdomsel -> cudaw "Reads the device name and architecture from"
                wisdomsel -> capexport "Exports captures with"

                capexport -> builder "Serializes"
                capexport -> args "Dumps argument data of"

                compiler -> fs "Reads sources and headers with"
            }

            tuner = container "Tuning tools" "Command-line script and Python package that read captures, tune them with Kernel Tuner, and write wisdom files." "Python" {

                tune = component "tune.py" "Command-line tool. Finds capture files, tunes each kernel, and skips kernels that already have wisdom for this device and problem size." "python/tune.py"
                reader = component "Capture reader" "load_tuning_problem: parses a capture into a tuning problem. Gives the kernel source, config space, restrictions, and input and output arrays." "python/kernel_launcher/reader.py"
                wisdomio = component "Wisdom I/O" "read_wisdom and write_wisdom: read and write wisdom files." "python/kernel_launcher/wisdom.py"

                tune -> reader "Loads captures with"
                tune -> wisdomio "Skips tuned kernels and writes results with"
            }

            capture = container "Capture files" "A tuning specification and the argument data of one kernel launch. Argument data can be compressed." "JSON and array files" "File"
            wisdomfiles = container "Wisdom files" "One file for each tuning key. Holds the best configuration for each device and problem size." "Text files (.wisdom)" "File"

            lib -> capture "Writes"
            lib -> wisdomfiles "Reads"
            tuner -> capture "Reads"
            tuner -> wisdomfiles "Reads and writes"
        }

        # External systems
        app = softwareSystem "Host application" "The C++ application of the developer. Links the library and calls it to launch kernels." "External"
        kt = softwareSystem "Kernel Tuner" "Python auto-tuner. Benchmarks the configurations of a captured kernel and finds the best one." "External"
        cuda = softwareSystem "CUDA toolkit and NVIDIA GPU" "CUDA driver, runtime and NVRTC, and the GPU that runs the kernels." "External"

        # Context-level relationships
        dev -> app "Writes, runs and ships"
        dev -> kl "Runs tuning with"
        app -> kl "Links and calls"
        kl -> kt "Tunes captured kernels with"
        kl -> cuda "Compiles and launches kernels on"
        kt -> cuda "Compiles and benchmarks kernels on"

        # Container-level relationships
        dev -> kl.tuner "Runs tune.py"
        app -> kl.lib "Links and calls"
        kl.lib -> cuda "Compiles and launches kernels on"
        kl.tuner -> kt "Tunes captures with"

        # Component-level relationships to other elements
        app -> kl.lib.kernel "Calls"
        app -> kl.lib.wkernel "Calls"
        app -> kl.lib.registry "Calls"
        kl.lib.compiler -> cuda "Compiles with NVRTC"
        kl.lib.cudaw -> cuda "Calls the driver API of"
        kl.lib.wisdomsel -> kl.wisdomfiles "Reads"
        kl.lib.capexport -> kl.capture "Writes"
        kl.tuner.tune -> kt "Tunes captures with"
        kl.tuner.reader -> kl.capture "Reads"
        kl.tuner.wisdomio -> kl.wisdomfiles "Reads and writes"
    }

    views {
        systemContext kl "SystemContext" "Kernel Launcher and the systems around it." {
            include *
            autolayout lr
        }

        container kl "Containers" "The library, the tuning tools, and the files they share." {
            include *
            autolayout lr
        }

        component kl.lib "LibraryComponents" "Main components of the C++ library." {
            include *
            autolayout tb
        }

        component kl.tuner "TunerComponents" "Components of the Python tuning tools." {
            include *
            autolayout lr
        }

        dynamic kl "CaptureAndTune" "How a kernel is captured, tuned, and then launched with its tuned configuration." {
            app -> kl.lib "Launch the kernel with KERNEL_LAUNCHER_CAPTURE set"
            kl.lib -> kl.capture "Write a capture of the launch"
            dev -> kl.tuner "Run tune.py on the captures"
            kl.tuner -> kl.capture "Read the capture"
            kl.tuner -> kt "Tune the captured kernel"
            kl.tuner -> kl.wisdomfiles "Write the best configuration for this device and problem size"
            app -> kl.lib "Run the application again"
            kl.lib -> kl.wisdomfiles "Read the best configuration"
            autolayout lr
        }

        dynamic kl.lib "LaunchWisdomKernel" "What happens on the first launch of a WisdomKernel." {
            app -> kl.lib.wkernel "Call launch()"
            kl.lib.wkernel -> kl.lib.wisdomsel "Ask for the configuration"
            kl.lib.wisdomsel -> kl.lib.cudaw "Get the device name and architecture"
            kl.lib.wisdomsel -> kl.wisdomfiles "Read the wisdom file"
            kl.lib.wisdomsel -> kl.lib.capexport "Export a capture, if a capture rule matches"
            kl.lib.capexport -> kl.capture "Write the capture"
            kl.lib.wkernel -> kl.lib.builder "Compile with the chosen configuration"
            kl.lib.builder -> kl.lib.compiler "Compile the source"
            kl.lib.compiler -> cuda "Run NVRTC"
            kl.lib.builder -> kl.lib.cudaw "Load the module and launch the kernel"
            autolayout lr
        }

        styles {
            element "Person" {
                shape Person
                background #1f4e79
                color #ffffff
            }
            element "Software System" {
                background #2b6cb0
                color #ffffff
            }
            element "External" {
                background #8a8f98
                color #ffffff
            }
            element "Container" {
                background #3b82c4
                color #ffffff
            }
            element "File" {
                shape Folder
            }
            element "Component" {
                background #7fb3e6
                color #0b2239
            }
        }
    }
}
