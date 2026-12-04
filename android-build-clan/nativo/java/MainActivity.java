package br.bar.clanmusicstudio;

import android.os.Bundle;
import com.getcapacitor.BridgeActivity;

public class MainActivity extends BridgeActivity {
    @Override
    public void onCreate(Bundle savedInstanceState) {
        registerPlugin(MotorAudioPlugin.class);
        super.onCreate(savedInstanceState);
    }
}
