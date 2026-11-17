package android.net;
import java.util.Objects;
public final class Uri {
    private final String value;private Uri(String value) { this.value=value; }
    public static Uri parse(String value) { return new Uri(value); }
    public static Uri withAppendedPath(Uri base,String path) { return parse(base+"/"+path); }
    public String toString() { return value; }
    public boolean equals(Object other) { return other instanceof Uri && value.equals(((Uri)other).value); }
    public int hashCode() { return Objects.hash(value); }
}
