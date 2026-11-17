package android.content;

import java.util.LinkedHashMap;
import java.util.Map;

/** Minimal event object with typed extras. */
public class Intent {
    private final String action;
    private final Map<String, Object> extras = new LinkedHashMap<>();

    public Intent(String action) {
        this.action = action;
    }

    public String getAction() {
        return action;
    }

    public Intent putExtra(String name, int value) {
        extras.put(name, value);
        return this;
    }

    public Intent putExtra(String name, Object value) {
        extras.put(name, value);
        return this;
    }

    public int getIntExtra(String name, int defaultValue) {
        Object value = extras.get(name);
        return value instanceof Integer ? (Integer) value : defaultValue;
    }

    public String getStringExtra(String name) {
        Object value = extras.get(name);
        return value instanceof String ? (String) value : null;
    }

    @SuppressWarnings("unchecked")
    public <T> T getParcelableExtra(String name) {
        return (T) extras.get(name);
    }
}
