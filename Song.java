public class Song {
    private String title;
    private String singer;
    private int duration;
    private static final String OUTPUT_FORMAT = "Title: %s, Singer: %s, Duration (in seconds): %d";

    public Song(String title, String singer, int duration) {
        this.title = title;
        this.singer = singer;
        this.duration = duration;
    }

    public String getTitle() {
        return title;
    }

    public String getSinger() {
        return singer;
    }

    @Override
    public String toString() {
        return String.format(OUTPUT_FORMAT, title, singer, duration);
    }
}
