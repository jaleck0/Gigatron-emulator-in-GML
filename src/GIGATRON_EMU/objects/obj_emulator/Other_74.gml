if (async_load[? "queue_id"] == queue) {
    var i = array_get_index(pending, async_load[? "buffer_id"]);
    if (i >= 0) {
        buffer_delete(pending[i]);
        array_delete(pending, i, 1);
    }
}