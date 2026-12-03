
function is_mobile()
{
	return global.device_type == DeviceType.Mobile
}

function is_desktop()
{
	return global.device_type == DeviceType.Desktop
}

function is_android()
{
	return global.device_os == DeviceOS.Android
}

function is_ios()
{
	return global.device_os == DeviceOS.iOS
}


function get_device_os()
{
	switch (os_type)
	{
		case os_android:
			return DeviceOS.Android
		case os_ios:
			return DeviceOS.iOS
		case os_windows:
			return DeviceOS.Windows
		case os_macosx:
			return DeviceOS.MacOS
		default:
			return DeviceOS.Unknown
	}
}

/// maps to the above
function get_device_os_name()
{
	switch (global.device_os)
	{
		case DeviceOS.Android:
			return "Android"
		case DeviceOS.iOS:
			return "iOS"
		case DeviceOS.Windows:
			return "Windows"
		case DeviceOS.MacOS:
			return "MacOS"
		default:
			return "Unknown"
	}
}
