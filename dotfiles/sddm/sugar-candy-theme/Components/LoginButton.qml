    import QtQuick 2.11                                                                                                                            
    import QtQuick.Controls 2.4                                                                                                                    
                                                                                                                                                   
    Button {                                                                                                                                       
        id: loginButton                                                                                                                            
        text: config.TranslateLogin || qsTr("Login")                                                                                               
        font.pointSize: root.font.pointSize * 0.9                                                                                                  
        anchors.horizontalCenter: parent.horizontalCenter                                                                                          
        anchors.bottom: parent.bottom                                                                                                              
        anchors.bottomMargin: 30                                                                                                                   
                                                                                                                                                   
        // ---- NEW BACKGROUND -------------------------------------------------                                                                   
        background: Rectangle {                                                                                                                    
            radius: config.RoundCorners / 2                                                                                                        
            color: root.palette.highlight               // solid accent colour                                                                     
            opacity: loginButton.pressed ? 0.8 : 1      // dim a bit when pressed                                                                  
            border.color: root.palette.highlight                                                                                                   
            border.width: 0                                                                                                                        
            anchors.fill: parent                                                                                                                   
                                                                                                                                                   
            // subtle inner glow to make the button “pop”                                                                                          
            layer.enabled: true                                                                                                                    
            layer.effect: DropShadow {                                                                                                             
                horizontalOffset: 0                                                                                                                
                verticalOffset: 2                                                                                                                  
                radius: 8                                                                                                                          
                samples: 16                                                                                                                        
                color: Qt.rgba(0,0,0,0.2)                                                                                                          
            }                                                                                                                                      
        }                                                                                                                                          
    }                                                                                                                                              
    EOF                                                                                                                                            
                                                                                                                                                   
    # Replace the placeholder virtual‑keyboard button (`id: vkb`) with our new button                                                              
    sudo sed -i '/id: vkb/,/}/c\    LoginButton { id: loginButton }' \                                                                             
        /usr/share/sddm/themes/sugar-candy/Main.qml                                                                                                
                                                                                                                                                   
    # --------------------------------------------------------------------                                                                         
    echo "All UI tweaks applied successfully."     
