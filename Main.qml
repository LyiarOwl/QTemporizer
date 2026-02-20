import QtQuick
import QtQuick.Controls.Fusion
import QtQuick.Layouts
import QtMultimedia
import QtCore
import NotifierApp



Window {
    width: 320
    height: 320
    minimumWidth: 320
    minimumHeight: 320
    maximumWidth: 320
    maximumHeight: 320
    visible: true
    title: qsTr("QTemporizer")
    color: "#242424"

    property int totalSeconds: 3600 // 1 hour
    property int initialSeconds: 3600
    property bool alreadyStarted: false

    function formatTime(totalSeconds) {
        let h = Math.floor(totalSeconds / 3600);
        let m = Math.floor((totalSeconds % 3600) / 60);
        let s = totalSeconds % 60;
        return String(h).padStart(2, '0') + ":" +
                String(m).padStart(2, '0') + ":"
                + String(s).padStart(2, '0');
    }

    Notifier {
        id: notifier
    }

    function showNotification() {
        notifier.notify("QTemporizer", "Times Up!");
    }

    SoundEffect {
        id: beepSound
        source: "qrc:/resources/beep.wav"
    }

    Timer {
        id: countdownTimer
        interval: 1000 // 1s
        repeat: true
        running: false
        onTriggered: {
            if (totalSeconds > 0) {
                totalSeconds--
            } else if (totalSeconds <= 0) {
                totalSeconds = 0;
                alreadyStarted = false;
                totalSeconds = initialSeconds;
                stop();
                beepSound.stop();
                beepSound.play();
                showNotification();
            }
            else {
                stop()
            }
        }
    }

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 12

        Text {
            Layout.alignment: Qt.AlignHCenter
            horizontalAlignment: Text.AlignHCenter
            font.pixelSize: 48
            text: formatTime(totalSeconds)

            color: "#f1f1f1"
        }
        Button {
            Layout.alignment: Qt.AlignHCenter
            text: "Set Duration"
            Layout.preferredWidth: 120
            onClicked: {
                countdownTimer.stop();
                durationDialog.open();
            }
        }
        Button {
            Layout.alignment: Qt.AlignHCenter
            text: {
                if (alreadyStarted && !countdownTimer.running)
                    return "Resume";
                else if (countdownTimer.running)
                    return "Pause";
                return "Start";
            }

            Layout.preferredWidth: 120
            onClicked: {
                countdownTimer.running = !countdownTimer.running;
                alreadyStarted = true;
            }
        }
        Button {
            Layout.alignment: Qt.AlignHCenter
            text: "Reset"
            Layout.preferredWidth: 120
            onClicked: {
                countdownTimer.stop();
                totalSeconds = initialSeconds;
                alreadyStarted = false;
            }
        }
    }

    Dialog {
        id: durationDialog
        modal: true
        anchors.centerIn: parent
        title: "Set Duration"
        standardButtons: Dialog.Ok | Dialog.Cancel
        // visible: true
        leftMargin: 12
        rightMargin: 12

        contentItem: ColumnLayout {
            spacing: 12
            RowLayout {
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    Text {
                        text: "Hours"
                        color: "#878787"
                    }

                    TextField {
                        id: hoursInput
                        Layout.fillWidth: true
                        inputMethodHints: Qt.ImhDigitsOnly
                        validator: IntValidator {
                            bottom: 0
                            top: 24
                        }
                    }
                }
                Text {
                    text: ':'
                    Layout.alignment: Qt.AlignBottom
                    color: "#878787"
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    Text {
                        text: "Minutes"
                        color: "#878787"
                    }

                    TextField {
                        id: minutesInput
                        Layout.fillWidth: true
                        inputMethodHints: Qt.ImhDigitsOnly
                        validator: IntValidator {
                            bottom: 0
                            top: 60
                        }
                    }
                }
                Text {
                    text: ':'
                    Layout.alignment: Qt.AlignBottom
                    color: "#878787"
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    Text {
                        text: "Seconds"
                        color: "#878787"
                    }

                    TextField {
                        id: secondsInput
                        Layout.fillWidth: true
                        inputMethodHints: Qt.ImhDigitsOnly
                        validator: IntValidator {
                            bottom: 0
                            top: 60
                        }
                    }
                }
            }
        }
        onOpened: {
            let h = Math.floor(totalSeconds/3600);
            let m = Math.floor((totalSeconds % 3600) / 60);
            let s = totalSeconds % 60;

            hoursInput.text = String(h).padStart(1, '0');
            minutesInput.text = String(m).padStart(1, '0');
            secondsInput.text = String(s).padStart(1, '0');
        }

        onAccepted: {
            let h = parseInt(hoursInput.text) || 0;
            let m = parseInt(minutesInput.text) || 0;
            let s = parseInt(secondsInput.text) || 0;

            totalSeconds = h * 3600 + m * 60 + s;
            initialSeconds = totalSeconds;

            countdownTimer.stop();
            alreadyStarted = false;
        }
    }
}
