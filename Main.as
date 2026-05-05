IO::File logFile;
bool isLogging = false;

void Main() {
    while (true) {
        auto state = VehicleState::ViewingPlayerState();
        
        if (state !is null && !isLogging) {
            StartNewLog();
        } 
        else if (state is null && isLogging) {
            StopLogging();
        }

        if (isLogging && state !is null) {
            WriteDataRow(state);
        }

        yield(); 
    }
}

void StartNewLog() {
    auto now = Time::Parse(Time::get_Stamp());
    string timestamp = now.Year + "-" 
                     + Text::Format("%02d", now.Month) + "-" 
                     + Text::Format("%02d", now.Day) + "_"
                     + Text::Format("%02d", now.Hour) + "-" 
                     + Text::Format("%02d", now.Minute) + "-" 
                     + Text::Format("%02d", now.Second);
    
    string path = IO::FromStorageFolder("Run_" + timestamp + ".csv");
    
    logFile.Open(path, IO::FileMode::Write);
    logFile.Write("GameTime,Speed_KMH,RPM,Gear\n");
    
    isLogging = true;
    print("Telemetry logging started: " + path);
}

void WriteDataRow(CSceneVehicleVisState@ state) {
    float speed = state.WorldVel.Length() * 3.6f;
    float rpm = VehicleState::GetRPM(state);
    int gear = state.CurGear;
    
    // Direct access through CTrackMania app class
    auto app = cast<CTrackMania>(GetApp());
    uint time = 0;
    
    // We check PlaygroundClientScriptAPI directly on the CurrentPlayground
    if (app.CurrentPlayground !is null && app.CurrentPlayground.PlaygroundClientScriptAPI !is null) {
        time = app.CurrentPlayground.PlaygroundClientScriptAPI.GameTime;
    }

    string row = time + "," + speed + "," + rpm + "," + gear + "\n";
    logFile.Write(row);
}

void StopLogging() {
    logFile.Close();
    isLogging = false;
    print("Telemetry logging stopped.");
}
