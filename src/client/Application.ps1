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

ScriptClass Application {
    static {
        # Historically this was 'ac70e3e2-a821-4d19-839c-b8af4515254b' but this application has been de-commissioned
        const DefaultAppId (strict-val [Guid] 'c98eb929-2053-4b03-b680-a5efcbd59035')
        const DefaultRedirectUri 'http://localhost' # Need to use localhost, otherwise web browser sign-in for MSAL on PS Core is not supported

        # Note that $PSVersionTable.Platform does not exist for Desktop edition
        $SupportsBrowserSignin = $true # Originally we'd set this automatically to force device code sign-in,
                                       # but device code sign-in is considered unsafe for production use so
                                       # users will need to force it explicitly. A key issue with device code
                                       # flow for example is the fact that it does not support
                                       # multi-factor authentication (MFA), which is now considered a
                                       # requirement in most organizations.
    }
}
