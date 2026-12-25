Get-NetAdapterAdvancedProperty -Name 'Wi-Fi' | Where-Object {$_.DisplayName -like '*Roaming*'}
Set-NetAdapterAdvancedProperty -Name 'Wi-Fi' -DisplayName 'Roaming Aggressiveness' -DisplayValue '1. Disabled'


