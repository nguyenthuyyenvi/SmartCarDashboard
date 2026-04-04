import QtQuick 2.15
import QtQuick.Layouts 1.15
import QtQuick.Controls 2.15
import "../themes"

Rectangle {
    id: weatherCard
    color: weatherCard.timeBasedBackgroundColor(currentHour)
    border.color: Theme.colors.cardBorder
    radius: 15

    // --- CÁC THUỘC TÍNH (PROPERTIES) ---
    property int currentHour: new Date().getHours()
    property double presentTemp: weatherManager.temperature

    // Thuộc tính này dùng cho Section chính (Thời tiết hiện tại)
    property string weatherCondition: getConditionByCode(weatherManager.weatherCode)

    // --- CÁC HÀM LOGIC (FUNCTIONS) ---

    // Hàm mới: Chuyển mã WMO sang chữ để chọn Icon/Background
    function getConditionByCode(code) {
        if (code === 0) return "Clear";
        if (code >= 1 && code <= 3) return "Cloudy";
        if (code >= 45 && code <= 48) return "Cloudy";
        if (code >= 51 && code <= 99) return "Rain";
        return "Clear";
    }

    function timeBasedBackgroundColor(hour) {
        if (hour >= 6 && hour < 17) return Theme.colors.accent;
        if (hour >= 17 && hour < 20) return Theme.colors.cardBorder;
        return Theme.colors.card;
    }

    function iconweatherChanged(condition, hour) {
        if (condition === "Rain") return "../../asset/icons/rainny.svg";
        if (condition === "Cloudy") return "../../asset/icons/cloud.svg";
        if (condition === "Clear") {
            return (hour >= 6 && hour <= 18) ? "../../asset/icons/sunny.svg" : "../../asset/icons/moon.svg";
        }
        return "../../asset/icons/sunny.svg";
    }

    function weatherChanged(condition, hour) {
        if (condition === "Rain") return "../../asset/wea/rain.png";
        if (condition === "Cloudy") return "../../asset/wea/cloud.png";
        if (hour >= 6 && hour < 8) return "../../asset/wea/6h_8h.png";
        if (hour >= 8 && hour < 15) return "../../asset/wea/15h_18h.png";
        if (hour >= 15 && hour < 18) return "../../asset/wea/15h_18h.png";
        return "../../asset/wea/18h_6h.png";
    }

    function textcolor(hour) { return Theme.colors.textMain; }

    // --- TIMERS CẬP NHẬT ---
    Timer {
        interval: 60000; running: true; repeat: true
        onTriggered: currentHour = new Date().getHours()
    }

    Timer {
        interval: 600000
        running: true; repeat: true; triggeredOnStart: true
        onTriggered: weatherManager.updateWeather(21.0285, 105.8542) // Tọa độ Hà Nội hoặc lấy động
    }

    // --- GIAO DIỆN CHÍNH ---
    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // PHẦN 1: THỜI TIẾT HIỆN TẠI
        Rectangle {
            id: presentweatherSection
            Layout.fillWidth: true
            Layout.preferredHeight: parent.height * (2 / 3)
            clip: true
            color: "transparent"

            Image {
                id: backgroundWeatherImg
                source: weatherCard.weatherChanged(weatherCard.weatherCondition, weatherCard.currentHour)
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
            }

            ColumnLayout {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: 35
                spacing: 2

                Text {
                    text: presentTemp.toFixed(1) + "°C"
                    font.pixelSize: 45
                    font.bold: true
                    color: weatherCard.textcolor(currentHour)
                    Layout.alignment: Qt.AlignHCenter
                }
            }

            // Hiệu ứng mưa (Rain Effect)
            Item {
                anchors.fill: parent
                visible: weatherCard.weatherCondition === "Rain"
                Repeater {
                    model: 15
                    delegate: Rectangle {
                        width: 2; height: 12; color: "#A0D8FF"; opacity: 0.5
                        x: Math.random() * parent.width
                        NumberAnimation on y {
                            from: -20; to: presentweatherSection.height;
                            duration: 1000 + Math.random() * 500;
                            loops: Animation.Infinite;
                            running: weatherCard.weatherCondition === "Rain"
                        }
                    }
                }
            }
        }

        // PHẦN 2: DỰ BÁO 4 GIỜ TỚI (Đây là phần thay đổi chính)
        Rectangle {
            id: future1hweather
            Layout.fillWidth: true
            Layout.preferredHeight: parent.height * (1 / 3)
            color: Theme.colors.card

            RowLayout {
                anchors.fill: parent
                anchors.margins: 10

                Repeater {
                    model: 4
                    delegate: ColumnLayout {
                        Layout.fillWidth: true

                        // Tính toán dữ liệu riêng cho từng cột giờ
                        property int forecastIndex: currentHour + index + 1
                        property int hCode: (weatherManager.hourlyWeatherCodes.length > forecastIndex) ? weatherManager.hourlyWeatherCodes[forecastIndex] : 0
                        property string hCondition: weatherCard.getConditionByCode(hCode)
                        property double hTemp: (weatherManager.hourlyTemps.length > forecastIndex) ? weatherManager.hourlyTemps[forecastIndex] : 0.0

                        Text {
                            text: (forecastIndex % 24) + "h"
                            color: weatherCard.textcolor(currentHour)
                            font.bold: true
                            Layout.alignment: Qt.AlignHCenter
                        }

                        Image {
                            // Cập nhật icon theo điều kiện của TỪNG GIỜ
                            source: weatherCard.iconweatherChanged(hCondition, forecastIndex % 24)
                            Layout.preferredWidth: 32
                            Layout.preferredHeight: 32
                            Layout.alignment: Qt.AlignHCenter
                        }

                        Text {
                            // Cập nhật nhiệt độ của TỪNG GIỜ
                            text: hTemp.toFixed(1) + "°"
                            color: weatherCard.textcolor(currentHour)
                            font.pixelSize: 14
                            Layout.alignment: Qt.AlignHCenter
                        }
                    }
                }
            }
        }
    }
}