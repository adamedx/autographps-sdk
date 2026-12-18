# Copyright 2026, Adam Edwards
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

# On Windows PowerShell (.NET Framework), the assembly binding performed by the
# runtime requires an exact assembly version match unless a binding redirect is
# configured. PowerShell modules cannot carry binding redirects, and some
# dependencies (e.g. MSAL and its transitive dependencies such as
# System.Text.Json and System.Memory) have mutually incompatible assembly
# version requirements that cannot all be satisfied at once. This results in
# a FileNotFoundException when binding one of the required versions.
#
# Registering an AppDomain.AssemblyResolve handler that loads assemblies by
# simple name from the module's library directory acts as a binding redirect
# substitute: the handler fires when the default (version-exact) binding fails,
# and the runtime accepts the assembly returned by the handler even if its
# assembly version does not match the requested one.
#
# The handler is implemented as a PowerShell class: PowerShell classes compile
# to real .NET types, so the resolve event can be wired with a delegate created
# from the class's method via CreateDelegate. A plain script block delegate
# proved unreliable for this purpose on Windows PowerShell: invoking the
# delegate can itself trigger further assembly resolution (e.g. for PowerShell's
# own satellite resource assemblies), which re-enters the handler and can lead
# to unbounded recursion.
#
# This is only needed on Windows PowerShell -- PowerShell Core (.NET) tolerates
# assembly version mismatches, so registration is a no-op on other editions.

class AutoGraphModuleLoadAssemblyResolver {
    static [string[]] $SearchPaths
    static [bool] $Registered = $false

    static [void] Register([string[]] $paths) {
        if ( [AutoGraphModuleLoadAssemblyResolver]::Registered ) {
            return
        }

        [AutoGraphModuleLoadAssemblyResolver]::SearchPaths = $paths

        $handler = [System.ResolveEventHandler]::CreateDelegate(
            [System.ResolveEventHandler],
            [AutoGraphModuleLoadAssemblyResolver],
            'Resolve'
        )

        [AppDomain]::CurrentDomain.add_AssemblyResolve($handler)
        [AutoGraphModuleLoadAssemblyResolver]::Registered = $true
    }

    static [System.Reflection.Assembly] Resolve([object] $sender, [System.ResolveEventArgs] $eventArgs) {
        $assemblyName = $null

        try {
            $assemblyName = [System.Reflection.AssemblyName]::new($eventArgs.Name)
        }
        catch {
            return $null
        }

        if ( [string]::IsNullOrEmpty($assemblyName.Name) ) {
            return $null
        }

        # Only neutral-culture assemblies from the module's library directories
        # can be satisfied here -- skip satellite/resource assemblies and any
        # culture-specific request, which should fall back to normal processing.
        if ( $assemblyName.CultureName ) {
            return $null
        }

        if ( $assemblyName.Name.EndsWith('.resources', [System.StringComparison]::OrdinalIgnoreCase) ) {
            return $null
        }

        foreach ( $path in [AutoGraphModuleLoadAssemblyResolver]::SearchPaths ) {
            $candidate = [System.IO.Path]::Combine($path, $assemblyName.Name + '.dll')

            if ( ! [System.IO.File]::Exists($candidate) ) {
                continue
            }

            try {
                return [System.Reflection.Assembly]::LoadFrom($candidate)
            }
            catch {
                # Try the next search path
                continue
            }
        }

        return $null
    }
}

function Register-ModuleAssemblyResolver {
    param(
        [Parameter(Mandatory = $true)]
        [string[]] $SearchPaths
    )

    if ( $PSEdition -ne 'Desktop' ) {
        return
    }

    if ( [AutoGraphModuleLoadAssemblyResolver]::Registered ) {
        return
    }

    [AutoGraphModuleLoadAssemblyResolver]::Register($SearchPaths)
}