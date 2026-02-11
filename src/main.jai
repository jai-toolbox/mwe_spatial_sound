#import "Sound_Player";
#import "Basic";
#import "Math";
#import "System";

#import "tbx/engine";
#import "tbx/opengl";
#import "tbx/geometry";
#import "tbx/camera";
#import "tbx/turns";
Input :: #import "Input";
Simp :: #import "Simp";

#import "GL";

main :: () {
    defer print("Program ended gracefully, if you stop seeing this then something bad happened.\n");

    wp3: Windowed_Program_3D;
    wp3.vsync = false;
    wp3.movement_mode = .GOD;
    wp3.window_name = "mwe_spatial_sound";
    init(*wp3);

    defer deinit(*wp3);

    my_sound_data := load_audio_file("data/flash.wav");

    box := create_itpc_with_color_variation(create_box());    
    box_render_index, box_local_to_world_index := buffer_object(*wp3.per_object_transform_renderer, box.indices, box.positions, box.rgb_colors);
    array_add(*wp3.object_indices_to_render, box_render_index);

    floor := create_itpc_with_color_variation(create_box(.{0, 0, 0}, 10, 1, 10));    
    floor_render_index := buffer_object(*wp3.per_object_transform_renderer, floor.indices, floor.positions, floor.rgb_colors);
    array_add(*wp3.object_indices_to_render, floor_render_index);

    sound_position := Vector3.{5, 0, 0};

    stream := make_stream(*my_sound_data, .GENERAL_SFX);
    stream.user_flags |= .SPATIALIZED;
    stream.position = sound_position;
    stream.inner_radius = 2.0;
    stream.outer_radius = 50.0;
    set_repeating(stream, true);
    start_playing(stream);

    rotation_time: float = 0.0;

    while !wp3.end_program {
        mark_frame_start(*wp3);
        
        rotation_time += wp3.delta_time;
        stream.position = .{cos_turns(rotation_time * 0.1) * 5.0, 1, sin_turns(rotation_time * 0.1) * 5.0};
        wp3.per_object_transform_renderer.local_to_world_matrices[box_local_to_world_index] = make_translation_matrix4(stream.position);

        per_frame_update(*wp3);
        render_scene(*wp3);

        sleep_to_maintain_max_fps(*wp3);
        mark_frame_end(*wp3);
    }
}

