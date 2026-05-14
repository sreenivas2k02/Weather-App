$PBExportHeader$w_main.srw
forward
global type w_main from window
end type
type st_10 from statictext within w_main
end type
type st_9 from statictext within w_main
end type
type st_8 from statictext within w_main
end type
type st_7 from statictext within w_main
end type
type st_6 from statictext within w_main
end type
type dw_1 from datawindow within w_main
end type
type st_add from statictext within w_main
end type
type p_location from picture within w_main
end type
type p_logo from picture within w_main
end type
type st_desc from statictext within w_main
end type
type st_title from statictext within w_main
end type
type st_welcome from statictext within w_main
end type
type st_sealevel from statictext within w_main
end type
type st_humidity from statictext within w_main
end type
type st_pressure from statictext within w_main
end type
type st_5 from statictext within w_main
end type
type st_4 from statictext within w_main
end type
type st_3 from statictext within w_main
end type
type p_sealevel from picture within w_main
end type
type p_humidity from picture within w_main
end type
type p_pressure from picture within w_main
end type
type st_wind from statictext within w_main
end type
type p_wind from picture within w_main
end type
type st_2 from statictext within w_main
end type
type st_1 from statictext within w_main
end type
type wb_1 from webbrowser within w_main
end type
type p_icon from picture within w_main
end type
type p_set from picture within w_main
end type
type p_rise from picture within w_main
end type
type st_temp from statictext within w_main
end type
type pb_1 from picturebutton within w_main
end type
type st_sunset from statictext within w_main
end type
type st_sunrise from statictext within w_main
end type
type st_temp_min from statictext within w_main
end type
type st_weather from statictext within w_main
end type
type st_city_name from statictext within w_main
end type
type st_temp_max from statictext within w_main
end type
type rr_2 from roundrectangle within w_main
end type
type p_1 from picture within w_main
end type
type sle_1 from singlelineedit within w_main
end type
type ddlb_city from dropdownlistbox within w_main
end type
type rr_1 from roundrectangle within w_main
end type
type p_bg from picture within w_main
end type
type rr_city_list from roundrectangle within w_main
end type
end forward

global type w_main from window
integer width = 3982
integer height = 1764
boolean titlebar = true
string title = "WEATHER APP"
boolean controlmenu = true
boolean minbox = true
boolean maxbox = true
boolean resizable = true
long backcolor = 67108864
string icon = "AppIcon!"
boolean center = true
st_10 st_10
st_9 st_9
st_8 st_8
st_7 st_7
st_6 st_6
dw_1 dw_1
st_add st_add
p_location p_location
p_logo p_logo
st_desc st_desc
st_title st_title
st_welcome st_welcome
st_sealevel st_sealevel
st_humidity st_humidity
st_pressure st_pressure
st_5 st_5
st_4 st_4
st_3 st_3
p_sealevel p_sealevel
p_humidity p_humidity
p_pressure p_pressure
st_wind st_wind
p_wind p_wind
st_2 st_2
st_1 st_1
wb_1 wb_1
p_icon p_icon
p_set p_set
p_rise p_rise
st_temp st_temp
pb_1 pb_1
st_sunset st_sunset
st_sunrise st_sunrise
st_temp_min st_temp_min
st_weather st_weather
st_city_name st_city_name
st_temp_max st_temp_max
rr_2 rr_2
p_1 p_1
sle_1 sle_1
ddlb_city ddlb_city
rr_1 rr_1
p_bg p_bg
rr_city_list rr_city_list
end type
global w_main w_main

type variables
DataStore lds_map_cache
 
end variables

forward prototypes
public function string of_formattimewithampm (datetime adt_time)
public function integer of_dynamicnavigation (double lat, double lon)
public subroutine of_getweather (string city)
end prototypes

public function string of_formattimewithampm (datetime adt_time);Integer li_Hour
String ls_AMPM, ls_Minute, ls_Hour
Time lt_Time


lt_Time = Time(adt_Time)
    // Get the hour and determine AM/PM
    li_Hour = Hour(lt_Time)
    If li_Hour >= 12 Then
        ls_AMPM = "AM"
        If li_Hour > 12 Then
            li_Hour -= 12
        End If
    Else
        ls_AMPM = "PM"
        If li_Hour = 0 Then
            li_Hour = 12
        End If
    End If

    // Format the hour and minute
    ls_Hour = String(li_Hour)
    ls_Minute = Right("0" + String(Minute(lt_Time)), 2)  // Ensures minutes display in 2 digits

    // Return formatted time string
    Return ls_Hour + ":" + ls_Minute + " " + ls_AMPM

end function

public function integer of_dynamicnavigation (double lat, double lon);string ls_MapURL,ls_MapHTML
integer val,li_FileNum

ls_MapURL = "https://www.openstreetmap.org/export/embed.html?bbox="+string(lon)+","+string(lat)+"&layer=mapnik"
ls_MapHTML = "<html><body style='margin:0;'><iframe src='" + ls_MapURL + "' width='100%' height='100%'></iframe></body></html>"


li_FileNum = FileOpen( &
   "C:\Users\dasappagarisreenivas\Downloads\WeatherApp\weather\map.html", &
   StreamMode!, Write!, Shared!, Replace!)
FileWrite(li_FileNum,ls_MapHTML)
FileClose(li_FileNum)

// Navigate the WebBrowser control to the updated HTML file
val = wb_1.Navigate("C:\Users\dasappagarisreenivas\Downloads\WeatherApp\weather\map.html")
return val
end function

public subroutine of_getweather (string city);RestClient lrc_P019
JsonParser lnv_JsonParser
JsonParser Json_Add
integer li_Row
String ls_P019_ResPonse, url, ls_city,ls_Res, ls_FormattedAddress,ls_suffix,response
Long ll_RootItem, ll_WeatherArray, ll_WeatherItem, ll_RootItemAdd
Long ll_MainItem, ll_SysItem,ll_Cord,ll_wind,ll_result, ll_FirstResult
String ls_WeatherDesc, ls_Name,ls_Icon,ls_IconPath,ls_IconURL,ls_url
Double ld_TempMax, ld_TempMin,ld_Temp, ls_Latitude, ls_Longitude,ld_wind,ld_pressure,ld_humidity,ld_sealevel
Datetime ldt_Sunrise, ldt_Sunset

// Initialize RestClient and JsonParser objects    
lrc_P019 = Create RestClient
lnv_JsonParser = Create JsonParser
Json_Add = Create JsonParser

// Get city name from Single-Line Edit (SLE) control

li_Row = lds_map_cache.Find("city = '" + city+ "'", 1, lds_map_cache.RowCount())
url = "https://api.openweathermap.org/data/2.5/weather?q=" + city + "&appid=87f3b87c2300078060a993252c679c30"
//ls_url = "https://wft-geo-db.p.rapidapi.com/v1/geo/places?namePrefix="+ls_city+"&sort=name&offset=0&limit=10"
  p_logo.visible = false
	 p_bg.visible = false
	st_welcome.visible = false
	 st_title.visible = false
	 st_desc.visible = false
    p_icon.visible = true
	 p_rise.visible = true
	 p_wind.visible = true
	 p_set.visible = true
	 wb_1.visible = true
	 rr_2.visible = true
	 st_temp.visible = true
	 st_weather.visible = true
	 p_pressure.visible = true
	 st_3.visible = true
	 st_pressure.visible = true
	 p_humidity.visible = true
	 st_4.visible = true
	 st_humidity.visible = true
	 p_sealevel.visible = true
	 st_5.visible = true
	 st_sealevel.visible = true
	 p_1.visible = true
	 st_1.visible = true
	 st_temp_max.visible = true
	 st_2.visible = true
	 st_temp_min.visible = true
	 st_wind.visible = true
	 st_sunset.visible = true
	 st_sunrise.visible = true
	 p_location.visible = true
	 st_add.visible = true
	
IF li_Row > 0 THEN
    // City found in the DataStore, use existing map
    MessageBox("Info", "Using cached map for: " + city)
    ls_Latitude = lds_map_cache.GetItemNumber(li_Row, "lat")
    ls_Longitude = lds_map_cache.GetItemNumber(li_Row, "lon")
	 lds_map_cache.InsertRow(0)
	 lds_map_cache.SetItem(1, "city", city)
    of_dynamicnavigation( ls_Latitude,  ls_Longitude)
ELSE
// Set request headers and send the GET request
lrc_P019.SetRequestHeaders("Content-Type:application/json;charset=UTF-8~r~nAccept-Encoding:gzip")
lrc_P019.SendGetRequest(url, ls_P019_ResPonse)
lnv_JsonParser.LoadString(ls_P019_ResPonse)


// Check for successful response
If lrc_P019.GetResponseStatusCode() = 200 Then
    // Display raw JSON response in Multi-Line Edit (MLE) control
//    mle_1.Text = ls_P019_ResPonse
 
    // Get root item of JSON
    ll_RootItem = lnv_JsonParser.GetRootItem()
    // Extract "name" (city name)
    ls_Name = lnv_JsonParser.GetItemString(ll_RootItem, "name")
    st_city_name.Text = ls_Name
	 
	 // get the wind object to get the wind speed nd direction
	 
	 ll_wind = lnv_JsonParser.GetItemObject(ll_RootItem,"wind")
	 ld_wind = lnv_JsonParser.getitemnumber(ll_wind,'speed')
	 st_wind.text = string(ld_wind )+" m/s"
	 
	 // Assume latitude and longitude are retrieved from the API response
	 // Retrieve the "coord" object
ll_Cord = lnv_JsonParser.GetItemObject(ll_RootItem, "coord")

// Get latitude and longitude from the "coord" object
ls_Latitude = lnv_JsonParser.GetItemNumber(ll_Cord, "lat")
ls_Longitude = lnv_JsonParser.GetItemNumber(ll_Cord, "lon")

ls_url = "https://api.opencagedata.com/geocode/v1/json?q="+string(ls_Latitude)+"%2C"+string(ls_Longitude)+"&key=b0b5164d0a934cbd8a829646be6e721c"
lrc_P019.SendGetRequest(ls_url, ls_Res)
Json_Add.LoadString(ls_Res)
ll_RootItemAdd =Json_Add.getrootitem()
ll_result = Json_Add.getitemarray(ll_RootItemAdd,'results')
ll_FirstResult = Json_Add.GetChildItem(ll_result, 1)
ls_FormattedAddress = Json_Add.GetItemString(ll_FirstResult, "formatted")
st_add.text = ls_FormattedAddress

// Construct the OpenStreetMap URL
String ls_MapURL = "https://static-maps.yandex.ru/1.x/?ll=80.2785,13.0878&z=12&l=map&size=600,400"


// Navigate the WebBrowser control to the map URL
of_dynamicnavigation(double(ls_Latitude),double(ls_Longitude))
lds_map_cache.SaveAs("map_cache.csv", Text!, TRUE)




    // Extract "weather" array and get description from the first item
    ll_WeatherArray = lnv_JsonParser.GetItemArray(ll_RootItem, "weather")
    ll_WeatherItem = lnv_JsonParser.GetChildItem(ll_WeatherArray, 1)
    ls_WeatherDesc = lnv_JsonParser.GetItemString(ll_WeatherItem, "description")
	 ls_Icon = lnv_JsonParser.GetItemString(ll_WeatherItem,"icon")
   ls_IconPath = "C:\Users\dasappagarisreenivas\Downloads\WeatherApp\weather\images\"+ls_Icon+".png"
	// Construct the URL for the weather icon
//ls_IconURL = "https://openweathermap.org/img/wn/" + ls_Icon + ".png"
  ls_suffix = right(ls_Icon,1)
 IF ls_suffix = "n" then
	 applytheme("Flat Design Silver")
	 rr_city_list.linecolor = rgb(192,192,192)
 ELSE
	 applytheme("Flat Design Orange")
	 rr_city_list.linecolor = rgb(255,165,0)
 END IF
// Load the image from the URL (if your application supports loading from URLs)
//phl_1.URL = ls_IconURL
	p_icon.PictureName = ls_IconPath
	
    st_weather.Text = ls_WeatherDesc
// Convert temperatures from Kelvin to Celsius
 ll_MainItem = lnv_JsonParser.GetItemObject(ll_RootItem, "main")
 ld_pressure = lnv_JsonParser.getitemnumber(ll_MainItem,"pressure")
 ld_humidity = lnv_JsonParser.getitemnumber(ll_MainItem,"humidity")
 ld_sealevel = lnv_JsonParser.getitemnumber(ll_MainItem,"sea_level")
 ld_Temp = lnv_JsonParser.GetItemNumber(ll_MainItem,"temp") - 273.15
ld_TempMax = lnv_JsonParser.GetItemNumber(ll_MainItem, "temp_max") - 273.15
ld_TempMin = lnv_JsonParser.GetItemNumber(ll_MainItem, "temp_min") - 273.15
st_temp.text = string(ld_Temp,"#.##") + "°C"
st_temp_max.Text = String(ld_TempMax, "#.##") + "°C"
st_temp_min.Text = String(ld_TempMin, "#.##") + "°C"

st_pressure.text = string(ld_pressure) + " hPa"
st_humidity.text = string(ld_humidity) + " %"
st_sealevel.text = string(ld_sealevel) + " hPa"


    // Extract "sys" object for sunrise and sunset times
    ll_SysItem = lnv_JsonParser.GetItemObject(ll_RootItem, "sys")
    ldt_Sunrise = lnv_JsonParser.GetItemDateTime(ll_SysItem, "sunrise")
    ldt_Sunset = lnv_JsonParser.GetItemDateTime(ll_SysItem, "sunset")
st_sunrise.Text = of_FormatTimeWithAMPM(ldt_Sunset)
st_sunset.Text = of_FormatTimeWithAMPM(ldt_Sunrise)
Else
    MessageBox("Error", "Invalid city!")
End If
end if
end subroutine

on w_main.create
this.st_10=create st_10
this.st_9=create st_9
this.st_8=create st_8
this.st_7=create st_7
this.st_6=create st_6
this.dw_1=create dw_1
this.st_add=create st_add
this.p_location=create p_location
this.p_logo=create p_logo
this.st_desc=create st_desc
this.st_title=create st_title
this.st_welcome=create st_welcome
this.st_sealevel=create st_sealevel
this.st_humidity=create st_humidity
this.st_pressure=create st_pressure
this.st_5=create st_5
this.st_4=create st_4
this.st_3=create st_3
this.p_sealevel=create p_sealevel
this.p_humidity=create p_humidity
this.p_pressure=create p_pressure
this.st_wind=create st_wind
this.p_wind=create p_wind
this.st_2=create st_2
this.st_1=create st_1
this.wb_1=create wb_1
this.p_icon=create p_icon
this.p_set=create p_set
this.p_rise=create p_rise
this.st_temp=create st_temp
this.pb_1=create pb_1
this.st_sunset=create st_sunset
this.st_sunrise=create st_sunrise
this.st_temp_min=create st_temp_min
this.st_weather=create st_weather
this.st_city_name=create st_city_name
this.st_temp_max=create st_temp_max
this.rr_2=create rr_2
this.p_1=create p_1
this.sle_1=create sle_1
this.ddlb_city=create ddlb_city
this.rr_1=create rr_1
this.p_bg=create p_bg
this.rr_city_list=create rr_city_list
this.Control[]={this.st_10,&
this.st_9,&
this.st_8,&
this.st_7,&
this.st_6,&
this.dw_1,&
this.st_add,&
this.p_location,&
this.p_logo,&
this.st_desc,&
this.st_title,&
this.st_welcome,&
this.st_sealevel,&
this.st_humidity,&
this.st_pressure,&
this.st_5,&
this.st_4,&
this.st_3,&
this.p_sealevel,&
this.p_humidity,&
this.p_pressure,&
this.st_wind,&
this.p_wind,&
this.st_2,&
this.st_1,&
this.wb_1,&
this.p_icon,&
this.p_set,&
this.p_rise,&
this.st_temp,&
this.pb_1,&
this.st_sunset,&
this.st_sunrise,&
this.st_temp_min,&
this.st_weather,&
this.st_city_name,&
this.st_temp_max,&
this.rr_2,&
this.p_1,&
this.sle_1,&
this.ddlb_city,&
this.rr_1,&
this.p_bg,&
this.rr_city_list}
end on

on w_main.destroy
destroy(this.st_10)
destroy(this.st_9)
destroy(this.st_8)
destroy(this.st_7)
destroy(this.st_6)
destroy(this.dw_1)
destroy(this.st_add)
destroy(this.p_location)
destroy(this.p_logo)
destroy(this.st_desc)
destroy(this.st_title)
destroy(this.st_welcome)
destroy(this.st_sealevel)
destroy(this.st_humidity)
destroy(this.st_pressure)
destroy(this.st_5)
destroy(this.st_4)
destroy(this.st_3)
destroy(this.p_sealevel)
destroy(this.p_humidity)
destroy(this.p_pressure)
destroy(this.st_wind)
destroy(this.p_wind)
destroy(this.st_2)
destroy(this.st_1)
destroy(this.wb_1)
destroy(this.p_icon)
destroy(this.p_set)
destroy(this.p_rise)
destroy(this.st_temp)
destroy(this.pb_1)
destroy(this.st_sunset)
destroy(this.st_sunrise)
destroy(this.st_temp_min)
destroy(this.st_weather)
destroy(this.st_city_name)
destroy(this.st_temp_max)
destroy(this.rr_2)
destroy(this.p_1)
destroy(this.sle_1)
destroy(this.ddlb_city)
destroy(this.rr_1)
destroy(this.p_bg)
destroy(this.rr_city_list)
end on

event open;
lds_map_cache = CREATE DataStore
lds_map_cache.DataObject = "dw_maps"  // DataWindow object for map caching

// Load any previously saved map data from a file (optional)
IF FileExists("map_cache.json") THEN
    lds_map_cache.ImportFile("map_cache.json")
	 dw_1.ShareData(lds_map_cache) 
    MessageBox("Info", "Map cache loaded successfully.")
ELSE
    MessageBox("Info", "No cached map data found.")
END IF

end event

type st_10 from statictext within w_main
boolean visible = false
integer x = 2949
integer y = 240
integer width = 608
integer height = 84
integer textsize = -12
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Segoe UI Semilight"
long textcolor = 33554432
long backcolor = 553648127
string text = "Popular cities"
boolean focusrectangle = false
end type

type st_9 from statictext within w_main
boolean visible = false
integer x = 3104
integer y = 996
integer width = 530
integer height = 108
integer textsize = -15
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Yu Gothic Light"
long textcolor = 33554432
string text = "Trivandrum"
alignment alignment = center!
boolean focusrectangle = false
end type

event doubleclicked;string ls_city
ls_city = st_9.text

of_getweather(ls_city)
end event

type st_8 from statictext within w_main
boolean visible = false
integer x = 3104
integer y = 804
integer width = 530
integer height = 108
integer textsize = -15
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Yu Gothic Light"
long textcolor = 33554432
string text = "Mumbai"
alignment alignment = center!
boolean focusrectangle = false
end type

event doubleclicked;string ls_city
ls_city = st_8.text

of_getweather(ls_city)
end event

type st_7 from statictext within w_main
boolean visible = false
integer x = 3104
integer y = 612
integer width = 530
integer height = 108
integer textsize = -15
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Yu Gothic Light"
long textcolor = 33554432
string text = "Bangalore"
alignment alignment = center!
boolean focusrectangle = false
end type

event doubleclicked;string ls_city
ls_city = st_7.text

of_getweather(ls_city)
end event

type st_6 from statictext within w_main
boolean visible = false
integer x = 3104
integer y = 420
integer width = 530
integer height = 108
integer textsize = -15
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Yu Gothic Light"
long textcolor = 33554432
string text = "Chennai"
alignment alignment = center!
boolean focusrectangle = false
end type

event doubleclicked;string ls_city
ls_city = st_6.text

of_getweather(ls_city)
end event

type dw_1 from datawindow within w_main
boolean visible = false
integer x = 1797
integer y = 76
integer width = 686
integer height = 400
integer taborder = 30
string title = "none"
string dataobject = "dw_maps"
boolean livescroll = true
borderstyle borderstyle = stylelowered!
end type

type st_add from statictext within w_main
boolean visible = false
integer x = 256
integer y = 452
integer width = 1015
integer height = 172
integer textsize = -8
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Segoe UI Semilight"
long textcolor = 33554432
long backcolor = 553648127
boolean focusrectangle = false
end type

type p_location from picture within w_main
boolean visible = false
integer x = 123
integer y = 456
integer width = 128
integer height = 108
string picturename = "C:\Users\dasappagarisreenivas\Downloads\WeatherApp\weather\images\placeholder.png"
boolean focusrectangle = false
end type

type p_logo from picture within w_main
integer x = 73
integer y = 64
integer width = 425
integer height = 352
string picturename = "C:\Users\dasappagarisreenivas\Downloads\WeatherApp\weather\images\logo.png"
boolean focusrectangle = false
end type

type st_desc from statictext within w_main
integer x = 1394
integer y = 980
integer width = 1125
integer height = 84
integer textsize = -10
integer weight = 700
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Bahnschrift SemiBold SemiConden"
long textcolor = 33554432
long backcolor = 553648127
string text = "search you desired city~'s weather status here"
boolean focusrectangle = false
end type

type st_title from statictext within w_main
integer x = 1106
integer y = 820
integer width = 1710
integer height = 184
integer textsize = -25
integer weight = 700
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Candara"
long textcolor = 33554432
long backcolor = 553648127
string text = "Open Weather Application"
boolean focusrectangle = false
end type

type st_welcome from statictext within w_main
integer x = 1659
integer y = 652
integer width = 585
integer height = 180
integer textsize = -20
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Yu Gothic"
long textcolor = 33554432
long backcolor = 553648127
string text = "Welcome!"
boolean focusrectangle = false
end type

type st_sealevel from statictext within w_main
boolean visible = false
integer x = 2903
integer y = 1512
integer width = 242
integer height = 80
integer textsize = -8
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Segoe UI Semibold"
long textcolor = 33554432
long backcolor = 553648127
boolean focusrectangle = false
end type

type st_humidity from statictext within w_main
boolean visible = false
integer x = 2295
integer y = 1512
integer width = 242
integer height = 80
integer textsize = -8
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Segoe UI Semibold"
long textcolor = 33554432
long backcolor = 553648127
boolean focusrectangle = false
end type

type st_pressure from statictext within w_main
boolean visible = false
integer x = 1687
integer y = 1512
integer width = 242
integer height = 68
integer textsize = -8
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Segoe UI Semibold"
long textcolor = 33554432
long backcolor = 553648127
boolean focusrectangle = false
end type

type st_5 from statictext within w_main
boolean visible = false
integer x = 2903
integer y = 1436
integer width = 288
integer height = 68
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Segoe UI Semilight"
long textcolor = 33554432
long backcolor = 553648127
string text = "Sea Level"
boolean focusrectangle = false
end type

type st_4 from statictext within w_main
boolean visible = false
integer x = 2295
integer y = 1436
integer width = 261
integer height = 68
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Segoe UI Semilight"
long textcolor = 33554432
long backcolor = 553648127
string text = "Humidity"
boolean focusrectangle = false
end type

type st_3 from statictext within w_main
boolean visible = false
integer x = 1687
integer y = 1436
integer width = 261
integer height = 68
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Segoe UI Semilight"
long textcolor = 33554432
long backcolor = 553648127
string text = "Pressure"
boolean focusrectangle = false
end type

type p_sealevel from picture within w_main
boolean visible = false
integer x = 2665
integer y = 1416
integer width = 206
integer height = 168
string picturename = "C:\Users\dasappagarisreenivas\Downloads\WeatherApp\weather\images\sea-level.png"
boolean focusrectangle = false
end type

type p_humidity from picture within w_main
boolean visible = false
integer x = 2103
integer y = 1432
integer width = 187
integer height = 156
string picturename = "C:\Users\dasappagarisreenivas\Downloads\WeatherApp\weather\images\humidity.png"
boolean focusrectangle = false
end type

type p_pressure from picture within w_main
boolean visible = false
integer x = 1454
integer y = 1416
integer width = 219
integer height = 184
string picturename = "C:\Users\dasappagarisreenivas\Downloads\WeatherApp\weather\images\pressure.png"
boolean focusrectangle = false
end type

type st_wind from statictext within w_main
boolean visible = false
integer x = 603
integer y = 304
integer width = 251
integer height = 68
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Segoe UI Semilight"
long textcolor = 33554432
boolean focusrectangle = false
end type

type p_wind from picture within w_main
boolean visible = false
integer x = 590
integer y = 76
integer width = 247
integer height = 208
string picturename = "C:\Users\dasappagarisreenivas\Downloads\WeatherApp\weather\images\wind.png"
boolean focusrectangle = false
end type

type st_2 from statictext within w_main
boolean visible = false
integer x = 3515
integer y = 1448
integer width = 402
integer height = 60
integer textsize = -8
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Segoe UI Semilight"
long textcolor = 33554432
string text = "Min Temp"
boolean focusrectangle = false
end type

type st_1 from statictext within w_main
boolean visible = false
integer x = 3515
integer y = 1280
integer width = 402
integer height = 60
integer textsize = -8
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Segoe UI Semilight"
long textcolor = 33554432
string text = "Max Temp"
boolean focusrectangle = false
end type

type wb_1 from webbrowser within w_main
boolean visible = false
integer x = 133
integer y = 656
integer width = 1157
integer height = 892
end type

type p_icon from picture within w_main
boolean visible = false
integer x = 1682
integer y = 236
integer width = 814
integer height = 604
boolean focusrectangle = false
end type

type p_set from picture within w_main
boolean visible = false
integer x = 1033
integer y = 76
integer width = 247
integer height = 208
string picturename = "C:\Users\dasappagarisreenivas\Downloads\WeatherApp\weather\images\sunset.png"
boolean focusrectangle = false
end type

type p_rise from picture within w_main
boolean visible = false
integer x = 151
integer y = 76
integer width = 247
integer height = 208
string picturename = "C:\Users\dasappagarisreenivas\Downloads\WeatherApp\weather\images\sunrise.png"
boolean focusrectangle = false
end type

type st_temp from statictext within w_main
boolean visible = false
integer x = 1682
integer y = 812
integer width = 937
integer height = 300
integer textsize = -40
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Segoe UI Semibold"
long textcolor = 33554432
long backcolor = 553648127
boolean focusrectangle = false
end type

type pb_1 from picturebutton within w_main
integer x = 3776
integer y = 52
integer width = 133
integer height = 112
integer taborder = 20
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
string pointer = "HyperLink!"
boolean default = true
string picturename = "C:\Users\dasappagarisreenivas\Downloads\WeatherApp\weather\images\search.png"
end type

event clicked;string ls_city

ls_city = sle_1.text
st_6.visible = true
rr_city_list.visible = true
st_7.visible = true
st_8.visible = true
st_9.visible = true
st_10.visible = true
of_getweather(ls_city)


end event

type st_sunset from statictext within w_main
boolean visible = false
integer x = 1029
integer y = 304
integer width = 265
integer height = 72
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Segoe UI Semilight"
long textcolor = 33554432
alignment alignment = center!
boolean focusrectangle = false
end type

type st_sunrise from statictext within w_main
boolean visible = false
integer x = 146
integer y = 304
integer width = 265
integer height = 84
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Segoe UI Semilight"
long textcolor = 33554432
alignment alignment = center!
boolean focusrectangle = false
end type

type st_temp_min from statictext within w_main
boolean visible = false
integer x = 3515
integer y = 1508
integer width = 402
integer height = 64
integer textsize = -10
integer weight = 700
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
long textcolor = 33554432
boolean focusrectangle = false
end type

type st_weather from statictext within w_main
boolean visible = false
integer x = 1682
integer y = 1080
integer width = 800
integer height = 216
integer textsize = -15
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Segoe UI Semibold"
long textcolor = 33554432
long backcolor = 553648127
boolean focusrectangle = false
end type

type st_city_name from statictext within w_main
boolean visible = false
integer x = 2112
integer y = 1192
integer width = 384
integer height = 144
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Segoe UI Semilight"
long textcolor = 33554432
long backcolor = 67108864
boolean focusrectangle = false
end type

type st_temp_max from statictext within w_main
boolean visible = false
integer x = 3515
integer y = 1336
integer width = 402
integer height = 68
boolean bringtotop = true
integer textsize = -10
integer weight = 700
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
long textcolor = 33554432
boolean focusrectangle = false
end type

type rr_2 from roundrectangle within w_main
boolean visible = false
long linecolor = 33554432
integer linethickness = 4
long fillcolor = 1073741824
integer x = 82
integer y = 32
integer width = 1271
integer height = 1572
integer cornerheight = 40
integer cornerwidth = 46
end type

type p_1 from picture within w_main
boolean visible = false
integer x = 3250
integer y = 1288
integer width = 293
integer height = 308
string picturename = "C:\Users\dasappagarisreenivas\Downloads\WeatherApp\weather\images\temprature.png"
boolean focusrectangle = false
end type

type sle_1 from singlelineedit within w_main
integer x = 2976
integer y = 56
integer width = 727
integer height = 96
integer taborder = 10
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Segoe UI Semibold"
long textcolor = 33554432
boolean border = false
string placeholder = "Enter the city"
end type

type ddlb_city from dropdownlistbox within w_main
boolean visible = false
integer x = 2958
integer y = 180
integer width = 763
integer height = 400
integer taborder = 20
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
boolean vscrollbar = true
borderstyle borderstyle = stylelowered!
end type

type rr_1 from roundrectangle within w_main
long linecolor = 33554432
integer linethickness = 4
long fillcolor = 1073741824
integer x = 2949
integer y = 40
integer width = 777
integer height = 128
integer cornerheight = 40
integer cornerwidth = 46
end type

type p_bg from picture within w_main
integer x = 37
integer y = 200
integer width = 3913
integer height = 1456
string picturename = "C:\Users\dasappagarisreenivas\Downloads\WeatherApp\weather\images\grass.jpg"
boolean focusrectangle = false
end type

type rr_city_list from roundrectangle within w_main
boolean visible = false
long linecolor = 65280
integer linethickness = 4
long fillcolor = 134217742
integer x = 2949
integer y = 352
integer width = 841
integer height = 832
integer cornerheight = 40
integer cornerwidth = 46
end type

