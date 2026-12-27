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

Describe 'New-GraphConnection cmdlet' {
    Context 'When the NoBrowserSigninUi parameter is specified' {
        It 'Should create a connection with NoBrowserUI set to true' {
            $connection = New-GraphConnection -NoBrowserSigninUi

            $connection.NoBrowserUI | Should Be $true
        }

        It 'Should honor the UseDeviceCodeSignIn alias' {
            $connection = New-GraphConnection -UseDeviceCodeSignIn

            $connection.NoBrowserUI | Should Be $true
        }
    }

    Context 'When the NoBrowserSigninUi parameter is not specified' {
        It 'Should create a connection with NoBrowserUI set to false' {
            $connection = New-GraphConnection

            $connection.NoBrowserUI | Should Be $false
        }
    }
}