package harness.isolation;
/** Source fixture for proving production statics do not leak across cases. */
public final class StaticHolder { private static int count;public static int increment() { return ++count; } }
