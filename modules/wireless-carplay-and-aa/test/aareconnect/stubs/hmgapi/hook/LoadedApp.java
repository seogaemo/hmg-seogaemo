package hmgapi.hook;

import android.content.Context;

public class LoadedApp {
    public final Context context;
    public final ClassLoader classLoader = LoadedApp.class.getClassLoader();
    public LoadedApp(Context context) { this.context = context; }
}
