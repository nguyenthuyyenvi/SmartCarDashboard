#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include "src/CarInfoModel.h"
#include "src/CarDataReceiver.h"
#include "musicplayer.h"
#include <QObject>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QJsonDocument>
#include <QJsonObject>
#include "WeatherManager.h"
#include "QDebug"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    qmlRegisterType<MusicPlayer>("MusicPlayerlib", 1, 0, "MusicPlayer");

    QQmlApplicationEngine engine;

    auto *carInfo = new CarInfoModel(&app);
    carInfo->setVehicleName("Vinfast");
    carInfo->setSpeed(0);
    carInfo->setRange(204);
    carInfo->setAverage(128.0);
    carInfo->setCapacity(35.5);
    carInfo->setImageSource("qrc:/qt/qml/SmartCarDashboard/asset/images/car_left.png");
    engine.rootContext()->setContextProperty("CarInfo", carInfo);

    // Connect to car simulator
    auto *dataReceiver = new CarDataReceiver(carInfo, &app);
    dataReceiver->connectToSimulator();
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []()
        { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);
    engine.loadFromModule("SmartCarDashboard", "Main");
    engine.addImportPath("qrc:/qml");
    WeatherManager weatherMgr;
    engine.rootContext()->setContextProperty("weatherManager", &weatherMgr);
    int weatherCode = weatherMgr.weatherCode();
    return app.exec();
}
