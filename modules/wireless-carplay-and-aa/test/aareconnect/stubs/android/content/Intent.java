package android.content;

public class Intent {
    public int extra = -1;
    public int getIntExtra(String name, int fallback) { return extra == -1 ? fallback : extra; }
}
