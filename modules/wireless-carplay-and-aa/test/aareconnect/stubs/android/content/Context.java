package android.content;

import android.net.wifi.WifiManager;
import java.io.File;

/** Host stand-in: only what AaReconnect uses. */
public class Context {
    public static final String WIFI_SERVICE = "wifi";
    public java.io.File dir;
    public WifiManager wifi;
    public BroadcastReceiver receiver;
    public IntentFilter filter;

    public Object getSystemService(String name) { return "wifi".equals(name) ? wifi : null; }
    public File getDir(String name, int mode) { return dir; }
    public Intent registerReceiver(BroadcastReceiver r, IntentFilter f) {
        receiver = r;
        filter = f;
        return null;
    }
}
