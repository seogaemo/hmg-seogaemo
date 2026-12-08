package android.os;

import java.util.ArrayList;

public class Handler {
    public final ArrayList<Runnable> pending = new ArrayList<Runnable>();
    public Handler() {}
    public Handler(Looper looper) {}
    public boolean post(Runnable r) { pending.add(r); return true; }
    public boolean postDelayed(Runnable r, long delay) { pending.add(r); return true; }
    public void removeCallbacks(Runnable r) { pending.remove(r); }
    public void runAll() {
        ArrayList<Runnable> copy = new ArrayList<Runnable>(pending);
        pending.clear();
        for (Runnable r : copy) r.run();
    }
}
