package hmgapi.hook;

import java.util.ArrayList;

public class ModContext {
    public final ArrayList<String> logs = new ArrayList<String>();
    public void log(String s) { logs.add(s); }
    public void error(String s, Throwable t) { logs.add(s + ": " + t); }
    public boolean settingBoolean(String key, boolean fallback) { return fallback; }
    public java.lang.reflect.Member hook(ClassLoader cl, String point, MethodHook hook) { return null; }
}
