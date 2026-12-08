package hmgapi.mods.wireless;

import android.content.Context;
import android.content.Intent;
import android.net.wifi.WifiManager;
import hmgapi.hook.LoadedApp;
import hmgapi.hook.ModContext;
import java.io.File;

/** Android Auto's hotspot-return reconnect: names-only reflection, phone storage and the AP trigger. */
public final class AaReconnectTest {
    static void require(boolean value, String label) {
        if (!value) throw new AssertionError(label);
    }

    public static final class Explorer {
        public String device;
        public String getConnectedDevice() { return device; }
    }

    public static final class Service {
        public Explorer mWirelessExplorer;
        public String called;
        public void connectWirelessSession(String phone) { called = phone; }
    }

    static Object lastPhone() throws Exception {
        java.lang.reflect.Field f = AaReconnect.class.getDeclaredField("lastPhone");
        f.setAccessible(true);
        return f.get(null);
    }

    static void clearLastPhone() throws Exception {
        java.lang.reflect.Field f = AaReconnect.class.getDeclaredField("lastPhone");
        f.setAccessible(true);
        f.set(null, null);
    }

    public static void main(String[] args) throws Exception {
        require(AaReconnect.apEnabled(13) && !AaReconnect.apEnabled(11) && !AaReconnect.apEnabled(12), "AP state");
        require(AaReconnect.validPhone("AA:BB:CC:DD:EE:FF"), "address");
        require(AaReconnect.validPhone("Pixel 8"), "device name");
        require(!AaReconnect.validPhone("") && !AaReconnect.validPhone(null), "empty");
        require(!AaReconnect.validPhone("../../x"), "path-like name refused");
        require(!AaReconnect.validPhone(new String(new char[65]).replace('\0', 'a')), "too long");

        File dir = new File(args[0], "runtime");
        AaReconnect.remember(dir, "AA:BB:CC:DD:EE:FF");
        require("AA:BB:CC:DD:EE:FF".equals(AaReconnect.remembered(dir)), "stored phone");
        AaReconnect.remember(dir, "bad/name");
        require("AA:BB:CC:DD:EE:FF".equals(AaReconnect.remembered(dir)), "invalid phone not stored");

        Service svc = new Service();
        svc.mWirelessExplorer = new Explorer();
        svc.mWirelessExplorer.device = "11:22:33:44:55:66";
        require("11:22:33:44:55:66".equals(AaReconnect.phone(AaReconnectTest.class.getClassLoader(), svc)), "connected device");
        svc.mWirelessExplorer.device = null;
        require(AaReconnect.phone(AaReconnectTest.class.getClassLoader(), svc) == null, "no device");
        require(AaReconnect.connect(svc, "AA:BB:CC:DD:EE:FF") && "AA:BB:CC:DD:EE:FF".equals(svc.called), "connect called");
        require(!AaReconnect.connect(new Object(), "AA"), "no method on another object");

        ModContext mod = new ModContext();
        Context context = new Context();
        context.dir = dir;
        context.wifi = new WifiManager();
        AaReconnect.install(mod, new LoadedApp(context));
        require(context.receiver != null, "AP receiver registered");
        AaReconnect.service = svc;
        svc.called = null;
        Intent intent = new Intent();
        intent.extra = 11;
        context.receiver.onReceive(context, intent);
        require(svc.called == null, "another AP state does nothing");
        require("AA:BB:CC:DD:EE:FF".equals(String.valueOf(lastPhone())), "last phone read at install");
        intent.extra = 13;
        context.receiver.onReceive(context, intent);
        // The delayed ask sits on the Handler made by install; run it through that Handler.
        java.lang.reflect.Field asker = AaReconnect.class.getDeclaredField("askLogged");
        asker.setAccessible(true);
        require(!((Boolean) asker.get(null)), "nothing asked before the delay");
        ((android.os.Handler) AaReconnect.main).runAll();
        require("AA:BB:CC:DD:EE:FF".equals(svc.called), "the phone is asked back after the hotspot returns: " + svc.called);
        require(lastPhone() == null, "the remembered phone is used once");
        System.out.println("AaReconnectTest ok");
    }
}
