package hmgapi.hook;

public class MethodHook {
    protected void beforeHookedMethod(Param p) {}
    protected void afterHookedMethod(Param p) {}
    protected void setResult(Object result) {}
    public static class Param { public Object thisObject; public Object[] args; }
}
