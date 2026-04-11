extends Resource
class_name MetadataDatabase

signal data_updated

@export var data: Array[MediaMetadata] = []

func filter_data(filter: String) -> Array[MediaMetadata]:
	filter = filter.to_lower()
	
	var result: Array[MediaMetadata] = []
	
	result = data.filter(
		func (e: MediaMetadata):
			if e.image_name.to_lower().contains(filter):
				return true
			
			for tag in e.image_tags:
				if tag.contains(filter):
					return true
			
			return false
	)
	
	return result

func find_by_file(file_name: String) -> MediaMetadata:
	var found_index: int = data.find_custom(
		func (e: MediaMetadata):
			return e.file_name == file_name
	)
	if found_index >= 0:
		return data[found_index]
	
	return null

func has_file(file_name: String) -> bool:
	return find_by_file(file_name) != null

func update_metadata(
	file_name: String,
	image_name: String,
	image_tags: Array[String]
) -> void:
	var metadata: MediaMetadata = MediaMetadata.new()
	metadata.file_name = file_name
	
	if has_file(file_name):
		metadata = find_by_file(file_name)
	else:
		data.append(metadata)
	
	metadata.image_name = image_name
	metadata.image_tags = image_tags
	data_updated.emit()

func delete_data(file_name: String) -> void:
	var found_index: int = data.find_custom(
		func (e: MediaMetadata):
			return e.file_name == file_name
	)
	if found_index >= 0:
		data_updated.emit()
		data.remove_at(found_index)
