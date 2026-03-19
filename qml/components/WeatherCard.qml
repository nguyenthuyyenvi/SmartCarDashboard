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
    property int rainChance: weatherManager.rainProbability
    property int humidity: weatherManager.humidity
    property double windSpeed: weatherManager.windSpeed

    // Mapping trạng thái thời tiết từ mã WMO
    property string weatherCondition: {
        var code = weatherManager.weatherCode;
        if (code === 0) return "Clear";
        if (code >= 1 && code <= 3) return "Cloudy";
        if (code >= 45 && code <= 48) return "Cloudy";
        if (code >= 51 && code <= 99) return "Rain";
        return "Clear";
    }

    // --- CÁC HÀM LOGIC (FUNCTIONS) ---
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
        onTriggered: weatherManager.updateWeather(10.823, 106.6296)
    }

    // --- GIAO DIỆN CHÍNH ---
    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // PHẦN 1: THỜI TIẾT HIỆN TẠI (2/3 chiều cao)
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

            // Khối thông tin nhiệt độ và chi tiết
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
                    style: Text.Outline
                    styleColor: Theme.isDark ? "#40FFFFFF" : "#40000000"
                }

                // 3 thông số bạn yêu cầu: Đã đồng bộ màu và Theme
                Column {
                    spacing: 1
                    Layout.alignment: Qt.AlignHCenter

                    Text {
                        text: "Khả năng có mưa: " + weatherCard.rainChance + "%"
                        font.pixelSize: 15; font.bold: true
                        color: weatherCard.textcolor(currentHour)
                        anchors.horizontalCenter: parent.horizontalCenter
                        style: Text.Outline
                        styleColor: Theme.isDark ? "#20FFFFFF" : "#20000000"
                    }
                    Text {
                        text: "Độ ẩm: " + weatherCard.humidity + "%"
                        font.pixelSize: 15; font.bold: true
                        color: weatherCard.textcolor(currentHour)
                        anchors.horizontalCenter: parent.horizontalCenter
                        style: Text.Outline
                        styleColor: Theme.isDark ? "#20FFFFFF" : "#20000000"
                    }
                    Text {
                        text: "Gió: " + weatherCard.windSpeed.toFixed(1) + " km/h"
                        font.pixelSize: 15; font.bold: true
                        color: weatherCard.textcolor(currentHour)
                        anchors.horizontalCenter: parent.horizontalCenter
                        style: Text.Outline
                        styleColor: Theme.isDark ? "#20FFFFFF" : "#20000000"
                    }
                }
            }

            // Hiệu ứng mưa rơi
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

        // PHẦN 2: DỰ BÁO 4 GIỜ TỚI (1/3 chiều cao)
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
                        Text {
                            text: ((currentHour + index + 1) % 24) + "h"
                            color: weatherCard.textcolor(currentHour)
                            font.bold: true
                            Layout.alignment: Qt.AlignHCenter
                        }
                        Image {
                            source: weatherCard.iconweatherChanged(weatherCard.weatherCondition, (currentHour + index + 1) % 24)
                            Layout.preferredWidth: 32
                            Layout.preferredHeight: 32
                            Layout.alignment: Qt.AlignHCenter
                        }
                    }
                }
            }
        }
    }
}
