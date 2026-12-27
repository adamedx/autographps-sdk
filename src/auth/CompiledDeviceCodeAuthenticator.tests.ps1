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

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$authenticatorFile = Join-Path $here 'CompiledDeviceCodeAuthenticator.ps1'

Describe 'CompiledDeviceCodeAuthenticator' {
    Context 'When compiling the device code authenticator' {
        It 'should compile the authenticator type without errors' {
            $type = 'CompiledDeviceCodeAuthenticator' -as [Type]

            if ( $type ) {
                # The type was already compiled earlier in this session (e.g., by a
                # prior device code sign-in attempt), so it cannot be compiled again --
                # just verify its shape
                Write-Verbose 'Authenticator type already compiled in this session -- skipping compilation'
            } else {
                # The authenticator requires the MSAL library to be loaded before it can
                # compile -- load it using the same mechanism as the auth provider
                $::.V2AuthProvider |=> InitializeProvider

                # The source file catches compilation errors and reports them as warnings,
                # so capture the warning stream to surface them in the test output
                $compileOutput = . $authenticatorFile 3>&1

                $compileWarnings = @( $compileOutput | Where-Object { $_ -is [System.Management.Automation.WarningRecord] } )

                if ( $compileWarnings.Count -gt 0 ) {
                    $compileWarnings | ForEach-Object { Write-Host $_.ToString() }
                }

                $compileWarnings.Count | Should Be 0
                $type = 'CompiledDeviceCodeAuthenticator' -as [Type]
            }

            $type | Should Not Be $null

            # Verify the compiled type exposes the entry point that the PowerShell
            # device code authenticator calls into
            $getTokenMethod = $type.GetMethod('GetTokenWithCode')
            $getTokenMethod | Should Not Be $null

            $parameterTypes = @( $getTokenMethod.GetParameters() | ForEach-Object ParameterType )
            $parameterTypes.Count | Should Be 4
            $parameterTypes[0] | Should Be ([Microsoft.Identity.Client.PublicClientApplication])
            $parameterTypes[2] | Should Be ([System.IO.MemoryStream])
            $parameterTypes[3] | Should Be ([System.Threading.ManualResetEvent])
        }
    }
}